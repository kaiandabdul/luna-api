// Fetches remote job listings from RemoteOK API and ingests them into opportunities table.
function "integrations/fetch_remoteok_jobs" {
  input {
    int limit?=50 filters=min:1|max:100
  }

  stack {
    // Track if API call failed
    var $api_error {
      value = false
    }
  
    var $api_error_message {
      value = ""
    }
  
    var $api_result {
      value = null
    }
  
    // Fetch jobs from RemoteOK with error handling
    try_catch {
      try {
        api.request {
          url = "https://remoteok.com/api?api=1"
          method = "GET"
          headers = []
            |push:"Accept: application/json"
            |push:"User-Agent: Luna-API/1.0"
          timeout = 30
        } as $api_result
      
        // Validate response exists - $api_result IS the response body directly
        conditional {
          if ($api_result == null || ($api_result|count) == 0) {
            var.update $api_error {
              value = true
            }
          
            var.update $api_error_message {
              value = "RemoteOK API returned empty response"
            }
          }
        }
      }
    
      catch {
        var.update $api_error {
          value = true
        }
      
        var.update $api_error_message {
          value = "Failed to connect to RemoteOK API"
        }
      }
    }
  
    // Early return if API failed
    conditional {
      if ($api_error) {
        return {
          value = {
            success       : false
            source        : "remoteok"
            jobs_found    : 0
            ingested_count: 0
            failed_count  : 0
            error         : $api_error_message
          }
        }
      }
    }
  
    // Get the response body - api.request returns parsed JSON directly to $api_result
    // RemoteOK returns array with first item being legal notice
    var $remoteok_response {
      value = $api_result|safe_array
    }
  
    debug.log {
      value = "RemoteOK API response count: " ~ ($remoteok_response|count)
    }
  
    // Transform jobs into opportunities
    var $opportunities {
      value = []
    }
  
    var $processed {
      value = 0
    }
  
    var $jobs_found {
      value = $remoteok_response|count
    }
  
    // Only process if we have jobs
    conditional {
      if ($jobs_found > 1) {
        foreach ($remoteok_response) {
          each as $job {
            // Only process if under limit and job has position (skip first legal notice item)
            conditional {
              if ($processed < $input.limit && $job.position != null && ($job.position|strlen) > 0) {
                // Extract skills from tags - tags is already an array
                var $skills {
                  value = $job.tags|safe_array
                }
              
                // Build description - handle null safely
                var $description {
                  value = "Remote " ~ $job.position ~ " position at " ~ ($job.company|first_notempty:"Company")
                }
              
                // Build title with company
                var $title {
                  value = $job.position ~ " at " ~ ($job.company|first_notempty:"Company")
                }
              
                // Build application URL - handle null safely
                var $app_url {
                  value = $job.url
                    |first_notempty:"https://remoteok.com"
                }
              
                // Create opportunity object
                var $opportunity {
                  value = {
                    title                    : $title
                    type                     : "job"
                    description              : $description
                    required_skills          : $skills
                    experience_level_required: "intermediate"
                    category                 : $job.tags|safe_array
                    location                 : $job.location|first_notempty:"Remote"
                    remote_eligible          : true
                    deadline                 : null
                    prize_pool               : null
                    application_url          : $app_url
                  }
                }
              
                array.push $opportunities {
                  value = $opportunity
                }
              
                math.add $processed {
                  value = 1
                }
              }
            }
          }
        }
      }
    }
  
    // Ingest opportunities if we have any
    var $ingest_result {
      value = {ingested_count: 0, failed_count: 0}
    }
  
    conditional {
      if (($opportunities|count) > 0) {
        function.run "data/ingest_opportunities" {
          input = {source: "remoteok", opportunities: $opportunities}
        } as $ingest_result
      }
    }
  
    debug.log {
      value = "RemoteOK sync complete: processed " ~ $processed ~ " jobs, ingested " ~ $ingest_result.ingested_count
    }
  }

  response = {
    success       : true
    source        : "remoteok"
    jobs_found    : $processed
    ingested_count: $ingest_result.ingested_count
    failed_count  : $ingest_result.failed_count
  }
}