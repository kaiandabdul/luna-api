// Search and filter opportunities with optional smart matching when developer_id is provided.
query opportunities_search verb=GET {
  input {
    // Comma-separated opportunity types to filter (hackathon,job,grant,scholarship,learning_resource,competition)
    text type? filters=trim
  
    // Comma-separated skills to filter by (e.g., TypeScript,AI)
    text skills? filters=trim
  
    // Experience level filter (beginner,intermediate,advanced,expert,any)
    text experience_level? filters=trim
  
    // Location filter (e.g., Remote, New York)
    text location? filters=trim
  
    // Filter for remote-only opportunities
    bool remote_only?
  
    // Filter opportunities with deadline before this date (ISO 8601)
    timestamp deadline_before?
  
    // Filter opportunities with deadline after this date (ISO 8601)
    timestamp deadline_after?
  
    // Sort by: deadline, relevance, created_at, prize_pool
    text sort_by?=relevance filters=trim
  
    // Number of results to return (max 100)
    int limit?=20 filters=min:1|max:100
  
    // Offset for pagination
    int offset? filters=min:0
  
    // Optional developer ID for smart matching - enables personalized relevance scoring
    uuid developer_id?
  }

  stack {
    // Parse type filter into array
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
  
    // Parse skills filter into array
    // Parsed skills filter array
    var $skills_filter {
      value = null
    }
  
    conditional {
      if ($input.skills != null && ($input.skills|strlen) > 0) {
        var.update $skills_filter {
          value = $input.skills|split:","
        }
      }
    }
  
    // Get developer profile if developer_id provided
    // Developer profile for smart matching
    var $developer {
      value = null
    }
  
    conditional {
      if ($input.developer_id != null) {
        // Get developer for smart matching
        db.get developers {
          field_name = "id"
          field_value = $input.developer_id
        } as $dev_result
      
        var.update $developer {
          value = $dev_result
        }
      }
    }
  
    // Build the query
    // Query all opportunities first, then filter in code for complex logic
    // Get all active opportunities
    db.query opportunities {
      where = $db.opportunities.expires_at ==? null || $db.opportunities.expires_at > "now"
      sort = {opportunities.created_at: "desc"}
      return = {type: "list"}
    } as $all_opportunities
  
    // Apply filters using foreach loops
    // Opportunities after filtering
    var $filtered_opportunities {
      value = $all_opportunities
    }
  
    // Filter by type
    conditional {
      if ($type_filter != null) {
        var $type_filtered {
          value = []
        }
      
        foreach ($filtered_opportunities) {
          each as $opp {
            conditional {
              if ($type_filter|in:$opp.type) {
                array.push $type_filtered {
                  value = $opp
                }
              }
            }
          }
        }
      
        var.update $filtered_opportunities {
          value = $type_filtered
        }
      }
    }
  
    // Filter by skills (opportunities that require any of the specified skills)
    conditional {
      if ($skills_filter != null) {
        var $skills_filtered {
          value = []
        }
      
        foreach ($filtered_opportunities) {
          each as $opp {
            var $matched_skills {
              value = $opp.required_skills|intersect:$skills_filter
            }
          
            conditional {
              if (($matched_skills|count) > 0) {
                array.push $skills_filtered {
                  value = $opp
                }
              }
            }
          }
        }
      
        var.update $filtered_opportunities {
          value = $skills_filtered
        }
      }
    }
  
    // Filter by experience level
    conditional {
      if ($input.experience_level != null && ($input.experience_level|strlen) > 0) {
        var $exp_filtered {
          value = []
        }
      
        foreach ($filtered_opportunities) {
          each as $opp {
            conditional {
              if ($opp.experience_level_required == $input.experience_level || $opp.experience_level_required == "any") {
                array.push $exp_filtered {
                  value = $opp
                }
              }
            }
          }
        }
      
        var.update $filtered_opportunities {
          value = $exp_filtered
        }
      }
    }
  
    // Filter by remote only
    conditional {
      if ($input.remote_only) {
        var $remote_filtered {
          value = []
        }
      
        foreach ($filtered_opportunities) {
          each as $opp {
            conditional {
              if ($opp.remote_eligible) {
                array.push $remote_filtered {
                  value = $opp
                }
              }
            }
          }
        }
      
        var.update $filtered_opportunities {
          value = $remote_filtered
        }
      }
    }
  
    // Filter by location
    conditional {
      if ($input.location != null && ($input.location|strlen) > 0) {
        var $location_lower {
          value = $input.location|to_lower
        }
      
        var $location_filtered {
          value = []
        }
      
        foreach ($filtered_opportunities) {
          each as $opp {
            var $opp_location_lower {
              value = $opp.location|to_lower
            }
          
            // Check if location matches using text.icontains
            text.icontains $opp_location_lower {
              value = $location_lower
            } as $location_match
          
            conditional {
              if ($location_match || $opp.remote_eligible) {
                array.push $location_filtered {
                  value = $opp
                }
              }
            }
          }
        }
      
        var.update $filtered_opportunities {
          value = $location_filtered
        }
      }
    }
  
    // Filter by deadline before
    conditional {
      if ($input.deadline_before != null) {
        var $deadline_before_filtered {
          value = []
        }
      
        foreach ($filtered_opportunities) {
          each as $opp {
            conditional {
              if ($opp.deadline != null && $opp.deadline < $input.deadline_before) {
                array.push $deadline_before_filtered {
                  value = $opp
                }
              }
            }
          }
        }
      
        var.update $filtered_opportunities {
          value = $deadline_before_filtered
        }
      }
    }
  
    // Filter by deadline after
    conditional {
      if ($input.deadline_after != null) {
        var $deadline_after_filtered {
          value = []
        }
      
        foreach ($filtered_opportunities) {
          each as $opp {
            conditional {
              if ($opp.deadline != null && $opp.deadline > $input.deadline_after) {
                array.push $deadline_after_filtered {
                  value = $opp
                }
              }
            }
          }
        }
      
        var.update $filtered_opportunities {
          value = $deadline_after_filtered
        }
      }
    }
  
    // Calculate match scores if developer provided
    // Opportunities with match scores
    var $opportunities_with_scores {
      value = []
    }
  
    conditional {
      if ($developer != null) {
        // Calculate match score for each opportunity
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
          
            var $opp_with_score {
              value = $opp
                |set:"match_score":$match_result.score
                |set:"match_reasons":$match_result.reasons
            }
          
            array.push $opportunities_with_scores {
              value = $opp_with_score
            }
          }
        }
      }
    
      else {
        // No developer - just add null scores
        foreach ($filtered_opportunities) {
          each as $opp {
            var $opp_with_score {
              value = $opp
                |set:"match_score":null
                |set:"match_reasons":[]
            }
          
            array.push $opportunities_with_scores {
              value = $opp_with_score
            }
          }
        }
      }
    }
  
    // Sort results
    // Sorted opportunities
    var $sorted_opportunities {
      value = $opportunities_with_scores
    }
  
    switch ($input.sort_by) {
      case ("deadline") {
        var.update $sorted_opportunities {
          value = $opportunities_with_scores
            |sort:"deadline":"timestamp":false
        }
      } break
    
      case ("relevance") {
        conditional {
          if ($developer != null) {
            var.update $sorted_opportunities {
              value = $opportunities_with_scores
                |sort:"match_score":"decimal":true
            }
          }
        }
      } break
    
      case ("created_at") {
        var.update $sorted_opportunities {
          value = $opportunities_with_scores
            |sort:"created_at":"timestamp":true
        }
      } break
    
      case ("prize_pool") {
        var.update $sorted_opportunities {
          value = $opportunities_with_scores|sort:"prize_pool":"decimal":true
        }
      } break
    }
  
    // Get total count before pagination
    // Total matching opportunities
    var $total_count {
      value = $sorted_opportunities|count
    }
  
    // Apply pagination
    // Paginated results
    var $paginated_opportunities {
      value = $sorted_opportunities|slice:$input.offset:$input.limit
    }
  
    // Format response using foreach
    // Formatted opportunity list
    var $response_opportunities {
      value = []
    }
  
    foreach ($paginated_opportunities) {
      each as $opp {
        var $formatted_opp {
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
            source                   : $opp.source
            match_score              : $opp.match_score
            match_reasons            : $opp.match_reasons
          }
        }
      
        array.push $response_opportunities {
          value = $formatted_opp
        }
      }
    }
  }

  response = {
    success       : true
    total_count   : $total_count
    returned_count: $response_opportunities|count
    offset        : $input.offset
    opportunities : $response_opportunities
  }
}