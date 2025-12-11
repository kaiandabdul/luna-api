// Fetches hackathon/opportunity announcements from DEV.to API and ingests them into opportunities table.
function "integrations/fetch_devto_opportunities" {
  input {
    text tag?=hackathon filters=trim
    int per_page?=30 filters=min:1|max:100
  }

  stack {
    // Build DEV.to API URL
    var $api_url {
      value = "https://dev.to/api/articles?tag=" ~ $input.tag ~ "&per_page=" ~ $input.per_page
    }
  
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
  
    // Fetch articles from DEV.to with error handling
    try_catch {
      try {
        api.request {
          url = $api_url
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
              value = "DEV.to API returned empty response"
            }
          }
        }
      }
    
      catch {
        var.update $api_error {
          value = true
        }
      
        var.update $api_error_message {
          value = "Failed to connect to DEV.to API"
        }
      }
    }
  
    // Early return if API failed
    conditional {
      if ($api_error) {
        return {
          value = {
            success       : false
            source        : "dev_community"
            articles_found: 0
            ingested_count: 0
            tag           : $input.tag
            error         : $api_error_message
          }
        }
      }
    }
  
    // Get the response body - api.request returns parsed JSON directly to $api_result
    // DEV.to returns array directly
    var $devto_response {
      value = $api_result|safe_array
    }
  
    debug.log {
      value = "DEV.to API response count: " ~ ($devto_response|count)
    }
  
    // Transform articles into opportunities
    var $opportunities {
      value = []
    }
  
    var $ingested_count {
      value = 0
    }
  
    var $articles_found {
      value = $devto_response|count
    }
  
    // Only process if we have articles
    conditional {
      if ($articles_found > 0) {
        foreach ($devto_response) {
          each as $article {
            // Skip articles without sufficient content
            conditional {
              if ($article.title != null && ($article.title|strlen) > 0) {
                // Extract skills from tags - tag_list is already an array
                var $skills {
                  value = $article.tag_list|safe_array
                }
              
                // Create opportunity object
                var $opportunity {
                  value = {
                    title                    : $article.title
                    type                     : "hackathon"
                    description              : $article.description|first_notempty:"No description available"
                    required_skills          : $skills
                    experience_level_required: "any"
                    category                 : $article.tag_list|safe_array
                    location                 : "Remote"
                    remote_eligible          : true
                    deadline                 : null
                    prize_pool               : null
                    application_url          : $article.url
                  }
                }
              
                array.push $opportunities {
                  value = $opportunity
                }
              }
            }
          }
        }
      }
    }
  
    // Ingest opportunities if we have any
    var $ingest_result {
      value = {ingested_count: 0}
    }
  
    conditional {
      if (($opportunities|count) > 0) {
        function.run "data/ingest_opportunities" {
          input = {source: "dev_community", opportunities: $opportunities}
        } as $ingest_result
      
        var.update $ingested_count {
          value = $ingest_result.ingested_count|first_notnull:0
        }
      }
    }
  
    debug.log {
      value = "DEV.to sync complete: fetched " ~ $articles_found ~ " articles, ingested " ~ $ingested_count ~ " opportunities"
    }
  }

  response = {
    success       : true
    source        : "dev_community"
    articles_found: $articles_found
    ingested_count: $ingested_count
    tag           : $input.tag
  }
}