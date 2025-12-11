query "search" verb=GET {
  description = "Search and filter opportunities with optional smart matching when developer_id is provided."

  input {
    text type? filters=trim {
      description = "Comma-separated opportunity types to filter (hackathon,job,grant,scholarship,learning_resource,competition)"
    }

    text skills? filters=trim {
      description = "Comma-separated skills to filter by (e.g., TypeScript,AI)"
    }

    text experience_level? filters=trim {
      description = "Experience level filter (beginner,intermediate,advanced,expert,any)"
    }

    text location? filters=trim {
      description = "Location filter (e.g., Remote, New York)"
    }

    bool remote_only?=0 {
      description = "Filter for remote-only opportunities"
    }

    timestamp deadline_before? {
      description = "Filter opportunities with deadline before this date (ISO 8601)"
    }

    timestamp deadline_after? {
      description = "Filter opportunities with deadline after this date (ISO 8601)"
    }

    text sort_by?=relevance filters=trim {
      description = "Sort by: deadline, relevance, created_at, prize_pool"
    }

    int limit?=20 filters=min:1|max:100 {
      description = "Number of results to return (max 100)"
    }

    int offset?=0 filters=min:0 {
      description = "Offset for pagination"
    }

    uuid developer_id? {
      description = "Optional developer ID for smart matching - enables personalized relevance scoring"
    }
  }

  stack {
    // Parse type filter into array
    var $type_filter {
      value = null
      description = "Parsed type filter array"
    }

    conditional {
      if ($input.type != null && ($input.type|strlen) > 0) {
        var.update $type_filter {
          value = $input.type|split:","
        }
      }
    }

    // Parse skills filter into array
    var $skills_filter {
      value = null
      description = "Parsed skills filter array"
    }

    conditional {
      if ($input.skills != null && ($input.skills|strlen) > 0) {
        var.update $skills_filter {
          value = $input.skills|split:","
        }
      }
    }

    // Get developer profile if developer_id provided
    var $developer {
      value = null
      description = "Developer profile for smart matching"
    }

    conditional {
      if ($input.developer_id != null) {
        db.get "developers" {
          field_name = "id"
          field_value = $input.developer_id
          description = "Get developer for smart matching"
        } as $dev_result

        var.update $developer {
          value = $dev_result
        }
      }
    }

    // Build the query
    // Query all opportunities first, then filter in code for complex logic
    db.query "opportunities" {
      where = $db.opportunities.expires_at ==? null || $db.opportunities.expires_at > "now"
      sort = {opportunities.created_at: "desc"}
      return = {type: "list"}
      description = "Get all active opportunities"
    } as $all_opportunities

    // Apply filters in code
    var $filtered_opportunities {
      value = $all_opportunities
      description = "Opportunities after filtering"
    }

    // Filter by type
    conditional {
      if ($type_filter != null) {
        var.update $filtered_opportunities {
          value = $filtered_opportunities|filter:($type_filter|in:$$.type)
        }
      }
    }

    // Filter by skills (opportunities that require any of the specified skills)
    conditional {
      if ($skills_filter != null) {
        var.update $filtered_opportunities {
          value = $filtered_opportunities|filter:(($$.required_skills|intersect:$skills_filter)|count) > 0
        }
      }
    }

    // Filter by experience level
    conditional {
      if ($input.experience_level != null && ($input.experience_level|strlen) > 0) {
        var.update $filtered_opportunities {
          value = $filtered_opportunities|filter:($$.experience_level_required == $input.experience_level || $$.experience_level_required == "any")
        }
      }
    }

    // Filter by remote only
    conditional {
      if ($input.remote_only == true) {
        var.update $filtered_opportunities {
          value = $filtered_opportunities|filter:$$.remote_eligible == true
        }
      }
    }

    // Filter by location
    conditional {
      if ($input.location != null && ($input.location|strlen) > 0) {
        var $location_lower {
          value = $input.location|to_lower
        }

        var.update $filtered_opportunities {
          value = $filtered_opportunities|filter:(($$.location|to_lower)|icontains:$location_lower) || $$.remote_eligible == true
        }
      }
    }

    // Filter by deadline
    conditional {
      if ($input.deadline_before != null) {
        var.update $filtered_opportunities {
          value = $filtered_opportunities|filter:$$.deadline != null && $$.deadline < $input.deadline_before
        }
      }
    }

    conditional {
      if ($input.deadline_after != null) {
        var.update $filtered_opportunities {
          value = $filtered_opportunities|filter:$$.deadline != null && $$.deadline > $input.deadline_after
        }
      }
    }

    // Calculate match scores if developer provided
    var $opportunities_with_scores {
      value = []
      description = "Opportunities with match scores"
    }

    conditional {
      if ($developer != null) {
        // Calculate match score for each opportunity
        foreach ($filtered_opportunities) {
          each as $opp {
            function.run "matching/calculate_match_score" {
              input = {
                developer_skills: $developer.skills,
                developer_experience_level: $developer.experience_level,
                developer_interests: $developer.interests,
                developer_location: $developer.location,
                developer_willing_to_relocate: $developer.willing_to_relocate,
                required_skills: $opp.required_skills,
                experience_level_required: $opp.experience_level_required,
                category: $opp.category,
                opportunity_location: $opp.location,
                remote_eligible: $opp.remote_eligible,
                deadline: $opp.deadline
              }
            } as $match_result

            var $opp_with_score {
              value = $opp|set:"match_score":$match_result.score|set:"match_reasons":$match_result.reasons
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
              value = $opp|set:"match_score":null|set:"match_reasons":[]
            }

            array.push $opportunities_with_scores {
              value = $opp_with_score
            }
          }
        }
      }
    }

    // Sort results
    var $sorted_opportunities {
      value = $opportunities_with_scores
      description = "Sorted opportunities"
    }

    switch ($input.sort_by) {
      case ("deadline") {
        var.update $sorted_opportunities {
          value = $opportunities_with_scores|sort:"deadline":"timestamp":false
        }
      } break

      case ("relevance") {
        conditional {
          if ($developer != null) {
            var.update $sorted_opportunities {
              value = $opportunities_with_scores|sort:"match_score":"decimal":true
            }
          }
        }
      } break

      case ("created_at") {
        var.update $sorted_opportunities {
          value = $opportunities_with_scores|sort:"created_at":"timestamp":true
        }
      } break

      case ("prize_pool") {
        var.update $sorted_opportunities {
          value = $opportunities_with_scores|sort:"prize_pool":"decimal":true
        }
      } break
    }

    // Get total count before pagination
    var $total_count {
      value = $sorted_opportunities|count
      description = "Total matching opportunities"
    }

    // Apply pagination
    var $paginated_opportunities {
      value = $sorted_opportunities|slice:$input.offset:$input.limit
      description = "Paginated results"
    }

    // Format response
    var $response_opportunities {
      value = $paginated_opportunities|map:{
        id: $$.id,
        title: $$.title,
        type: $$.type,
        description: $$.description,
        required_skills: $$.required_skills,
        experience_level_required: $$.experience_level_required,
        category: $$.category,
        location: $$.location,
        remote_eligible: $$.remote_eligible,
        deadline: $$.deadline,
        prize_pool: $$.prize_pool,
        application_url: $$.application_url,
        source: $$.source,
        match_score: $$.match_score,
        match_reasons: $$.match_reasons
      }
      description = "Formatted opportunity list"
    }
  }

  response = {
    success: true,
    total_count: $total_count,
    returned_count: ($response_opportunities|count),
    offset: $input.offset,
    opportunities: $response_opportunities
  }

  history = "inherit"
}
