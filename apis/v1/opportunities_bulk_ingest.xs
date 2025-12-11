// Bulk ingest opportunities from various sources. Used for data population and external integrations.
query opportunities_bulk_ingest verb=POST {
  input {
    // Source of the opportunity data
    enum source {
      values = [
        "dev_community"
        "twitter_hackathons"
        "github_jobs"
        "producthunt"
        "external_api"
        "manual"
      ]
    
    }
  
    // Array of opportunity objects to ingest
    json opportunities
  }

  stack {
    // Ensure opportunities is an array
    var $opportunities_array {
      value = $input.opportunities|safe_array
    }
  
    precondition (($opportunities_array|count) > 0) {
      error_type = "inputerror"
      error = "At least one opportunity is required"
    }
  
    precondition (($opportunities_array|count) <= 100) {
      error_type = "inputerror"
      error = "Maximum 100 opportunities per request"
    }
  
    // Counter for successfully ingested opportunities
    var $ingested_count {
      value = 0
    }
  
    // Counter for failed ingestions
    var $failed_count {
      value = 0
    }
  
    // Array of error messages
    var $errors {
      value = []
    }
  
    // Process each opportunity
    foreach ($opportunities_array) {
      each as $opp {
        try_catch {
          try {
            // Validate required fields
            precondition ($opp.title != null && ($opp.title|strlen) > 0) {
              error_type = "validation"
              error = "Title is required"
            }
          
            precondition ($opp.type != null) {
              error_type = "validation"
              error = "Type is required"
            }
          
            precondition ($opp.application_url != null && ($opp.application_url|strlen) > 0) {
              error_type = "validation"
              error = "Application URL is required"
            }
          
            // Set defaults for optional fields
            var $required_skills {
              value = ($opp.required_skills|first_notnull:[])|safe_array
            }
          
            var $category {
              value = ($opp.category|first_notnull:[])|safe_array
            }
          
            var $experience_level_required {
              value = $opp.experience_level_required|first_notnull:"any"
            }
          
            var $remote_eligible {
              value = $opp.remote_eligible|first_notnull:false
            }
          
            // Create the opportunity
            // Create opportunity record
            db.add opportunities {
              data = {
                title                    : $opp.title|trim
                type                     : $opp.type
                description              : ($opp.description|first_notnull:"")|trim
                required_skills          : $required_skills
                experience_level_required: $experience_level_required
                category                 : $category
                location                 : $opp.location|first_notnull:null
                remote_eligible          : $remote_eligible
                deadline                 : $opp.deadline|first_notnull:null
                prize_pool               : $opp.prize_pool|first_notnull:null
                application_url          : $opp.application_url|trim
                source                   : $input.source
                view_count               : 0
                application_count        : 0
                created_at               : "now"
                updated_at               : "now"
                expires_at               : $opp.expires_at|first_notnull:null
              }
            } as $new_opp
          
            math.add $ingested_count {
              value = 1
            }
          }
        
          catch {
            math.add $failed_count {
              value = 1
            }
          
            array.push $errors {
              value = "Failed to ingest: " ~ ($opp.title|first_notnull:"Unknown") ~ " - " ~ $error.message
            }
          }
        }
      }
    }
  
    debug.log {
      value = "Bulk ingest completed - Source: " ~ $input.source ~ ", Ingested: " ~ $ingested_count ~ ", Failed: " ~ $failed_count
    }
  }

  response = {
    success       : true
    source        : $input.source
    ingested_count: $ingested_count
    failed_count  : $failed_count
    errors        : $errors
    message       : "Successfully ingested " ~ $ingested_count ~ " opportunities"
  }

  history = false
}