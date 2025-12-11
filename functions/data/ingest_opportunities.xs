// Helper function to ingest opportunities from external sources.
// This is a wrapper around bulk_ingest for internal use by integration functions.
function "data/ingest_opportunities" {
  input {
    // Source identifier for the opportunities
    text source filters=trim
  
    // Array of opportunity objects to ingest
    json opportunities
  }

  stack {
    var $ingested_count {
      value = 0
    }
  
    var $failed_count {
      value = 0
    }
  
    var $errors {
      value = []
    }
  
    // Ensure opportunities is an array
    var $opps_array {
      value = $input.opportunities|safe_array
    }
  
    // Process each opportunity
    foreach ($opps_array) {
      each as $opp {
        try_catch {
          try {
            // Skip if no title
            conditional {
              if ($opp.title != null && ($opp.title|strlen) > 0) {
                // Set defaults for optional fields
                var $safe_skills {
                  value = $opp.required_skills|first_notempty:[]
                }
              
                var $safe_category {
                  value = $opp.category|first_notempty:[]
                }
              
                var $safe_exp_level {
                  value = $opp.experience_level_required|first_notempty:"any"
                }
              
                var $safe_remote {
                  value = $opp.remote_eligible|first_notnull:false
                }
              
                // Insert into database
                db.add opportunities {
                  data = {
                    title                    : $opp.title
                    type                     : $opp.type|first_notempty:"hackathon"
                    description              : $opp.description|first_notempty:"No description available"
                    required_skills          : $safe_skills
                    experience_level_required: $safe_exp_level
                    category                 : $safe_category
                    location                 : $opp.location|first_notempty:"Remote"
                    remote_eligible          : $safe_remote
                    deadline                 : $opp.deadline
                    prize_pool               : $opp.prize_pool
                    application_url          : $opp.application_url
                    source                   : $input.source
                    view_count               : 0
                    application_count        : 0
                    created_at               : "now"
                    updated_at               : "now"
                  }
                } as $new_opp
              
                math.add $ingested_count {
                  value = 1
                }
              }
            }
          }
        
          catch {
            math.add $failed_count {
              value = 1
            }
          
            array.push $errors {
              value = "Error processing opportunity"
            }
          }
        }
      }
    }
  
    debug.log {
      value = "Ingested " ~ $ingested_count ~ " opportunities from " ~ $input.source ~ ", failed: " ~ $failed_count
    }
  }

  response = {
    success       : true
    source        : $input.source
    ingested_count: $ingested_count
    failed_count  : $failed_count
    errors        : $errors
  }
}