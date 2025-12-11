// Get opportunities perfectly matched to a specific developer's profile, sorted by match score.
query opportunities_matching verb=GET {
  input {
    // Developer ID to match opportunities for
    uuid developer_id
  
    // Comma-separated opportunity types to filter (hackathon,job,grant)
    text type? filters=trim
  
    // Number of results to return (max 100)
    int limit?=25 filters=min:1|max:100
  
    // Offset for pagination
    int offset? filters=min:0
  
    // Minimum match score to include (default: 50)
    decimal min_match_score?=50 filters=min:0|max:100
  }

  stack {
    // Get developer profile
    // Get developer profile for matching
    db.get developers {
      field_name = "id"
      field_value = $input.developer_id
    } as $developer
  
    precondition ($developer != null) {
      error_type = "notfound"
      error = "Developer not found"
    }
  
    // Parse type filter
    // Parsed type filter array
    var $type_filter {
      value = null
    }
  
    conditional {
      if ($input.type != null && ($input.type|strlen) > 0) {
        var.update $type_filter {
          value = $input.type|split:","
        }
      }
    }
  
    // Get all active opportunities
    // Get all active opportunities
    db.query opportunities {
      where = $db.opportunities.expires_at ==? null || $db.opportunities.expires_at > "now"
      sort = {opportunities.created_at: "desc"}
      return = {type: "list"}
    } as $all_opportunities
  
    // Filter by type if specified using foreach
    // Type-filtered opportunities
    var $filtered_opportunities {
      value = []
    }
  
    conditional {
      if ($type_filter != null) {
        foreach ($all_opportunities) {
          each as $opp {
            conditional {
              if ($type_filter|in:$opp.type) {
                array.push $filtered_opportunities {
                  value = $opp
                }
              }
            }
          }
        }
      }
    
      else {
        var.update $filtered_opportunities {
          value = $all_opportunities
        }
      }
    }
  
    // Also filter by developer's looking_for preferences using foreach
    conditional {
      if (($developer.looking_for|count) > 0) {
        // Map looking_for to opportunity types
        // Map looking_for to opportunity types
        var $looking_for_types {
          value = []
        }
      
        foreach ($developer.looking_for) {
          each as $looking {
            var $mapped_type {
              value = $looking
            }
          
            conditional {
              if ($looking == "hackathons") {
                var.update $mapped_type {
                  value = "hackathon"
                }
              }
            
              elseif ($looking == "jobs") {
                var.update $mapped_type {
                  value = "job"
                }
              }
            
              elseif ($looking == "grants") {
                var.update $mapped_type {
                  value = "grant"
                }
              }
            
              elseif ($looking == "scholarships") {
                var.update $mapped_type {
                  value = "scholarship"
                }
              }
            
              elseif ($looking == "learning") {
                var.update $mapped_type {
                  value = "learning_resource"
                }
              }
            
              elseif ($looking == "competitions") {
                var.update $mapped_type {
                  value = "competition"
                }
              }
            }
          
            array.push $looking_for_types {
              value = $mapped_type
            }
          }
        }
      
        // Filter opportunities by looking_for types
        var $preference_filtered {
          value = []
        }
      
        foreach ($filtered_opportunities) {
          each as $opp {
            conditional {
              if ($looking_for_types|in:$opp.type) {
                array.push $preference_filtered {
                  value = $opp
                }
              }
            }
          }
        }
      
        var.update $filtered_opportunities {
          value = $preference_filtered
        }
      }
    }
  
    // Calculate match scores for each opportunity
    // Opportunities with match scores
    var $matches {
      value = []
    }
  
    foreach ($filtered_opportunities) {
      each as $opp {
        function.run "matching/calculate_match_score" {
          input = {
            developer_skills             : $developer.skills
            developer_experience_level   : $developer.experience_level
            developer_interests          : $developer.interests
            developer_location           : $developer.location
            developer_willing_to_relocate: $developer.willing_to_relocate
            required_skills              : $opp.required_skills
            experience_level_required    : $opp.experience_level_required
            category                     : $opp.category
            opportunity_location         : $opp.location
            remote_eligible              : $opp.remote_eligible
            deadline                     : $opp.deadline
          }
        } as $match_result
      
        // Only include if meets minimum score
        conditional {
          if ($match_result.score >= $input.min_match_score) {
            var $match_entry {
              value = {
                id                       : $opp.id
                title                    : $opp.title
                type                     : $opp.type
                description              : $opp.description
                required_skills          : $opp.required_skills
                experience_level_required: $opp.experience_level_required
                category                 : $opp.category
                location                 : $opp.location
                remote_eligible          : $opp.remote_eligible
                deadline                 : $opp.deadline
                prize_pool               : $opp.prize_pool
                application_url          : $opp.application_url
                match_score              : $match_result.score
                match_reasons            : $match_result.reasons
              }
            }
          
            array.push $matches {
              value = $match_entry
            }
          }
        }
      }
    }
  
    // Sort by match score descending
    // Matches sorted by score
    var $sorted_matches {
      value = $matches
        |sort:"match_score":"decimal":true
    }
  
    // Get total count before pagination
    // Total matching opportunities
    var $total_matches {
      value = $sorted_matches|count
    }
  
    // Apply pagination
    // Paginated match results
    var $paginated_matches {
      value = $sorted_matches|slice:$input.offset:$input.limit
    }
  }

  response = {
    success        : true
    developer_id   : $developer.id
    developer_name : $developer.name
    total_matches  : $total_matches
    returned_count : $paginated_matches|count
    offset         : $input.offset
    min_match_score: $input.min_match_score
    matches        : $paginated_matches
  }
}