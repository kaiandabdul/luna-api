query "matching" verb=GET {
  description = "Get opportunities perfectly matched to a specific developer's profile, sorted by match score."

  input {
    uuid developer_id {
      description = "Developer ID to match opportunities for"
    }

    text type? filters=trim {
      description = "Comma-separated opportunity types to filter (hackathon,job,grant)"
    }

    int limit?=25 filters=min:1|max:100 {
      description = "Number of results to return (max 100)"
    }

    int offset?=0 filters=min:0 {
      description = "Offset for pagination"
    }

    decimal min_match_score?=50 filters=min:0|max:100 {
      description = "Minimum match score to include (default: 50)"
    }
  }

  stack {
    // Get developer profile
    db.get "developers" {
      field_name = "id"
      field_value = $input.developer_id
      description = "Get developer profile for matching"
    } as $developer

    precondition ($developer != null) {
      error_type = "notfound"
      error = "Developer not found"
    }

    // Parse type filter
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

    // Get all active opportunities
    db.query "opportunities" {
      where = $db.opportunities.expires_at ==? null || $db.opportunities.expires_at > "now"
      sort = {opportunities.created_at: "desc"}
      return = {type: "list"}
      description = "Get all active opportunities"
    } as $all_opportunities

    // Filter by type if specified
    var $filtered_opportunities {
      value = $all_opportunities
      description = "Type-filtered opportunities"
    }

    conditional {
      if ($type_filter != null) {
        var.update $filtered_opportunities {
          value = $all_opportunities|filter:($type_filter|in:$$.type)
        }
      }
    }

    // Also filter by developer's looking_for preferences
    conditional {
      if (($developer.looking_for|count) > 0) {
        var $looking_for_types {
          value = $developer.looking_for|map:(($$ == "hackathons") ? "hackathon" : (($$ == "jobs") ? "job" : (($$ == "grants") ? "grant" : (($$ == "scholarships") ? "scholarship" : (($$ == "learning") ? "learning_resource" : (($$ == "competitions") ? "competition" : $$))))))
          description = "Map looking_for to opportunity types"
        }

        var.update $filtered_opportunities {
          value = $filtered_opportunities|filter:($looking_for_types|in:$$.type)
        }
      }
    }

    // Calculate match scores for each opportunity
    var $matches {
      value = []
      description = "Opportunities with match scores"
    }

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

        // Only include if meets minimum score
        conditional {
          if ($match_result.score >= $input.min_match_score) {
            var $match_entry {
              value = {
                id: $opp.id,
                title: $opp.title,
                type: $opp.type,
                description: $opp.description,
                required_skills: $opp.required_skills,
                experience_level_required: $opp.experience_level_required,
                category: $opp.category,
                location: $opp.location,
                remote_eligible: $opp.remote_eligible,
                deadline: $opp.deadline,
                prize_pool: $opp.prize_pool,
                application_url: $opp.application_url,
                match_score: $match_result.score,
                match_reasons: $match_result.reasons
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
    var $sorted_matches {
      value = $matches|sort:"match_score":"decimal":true
      description = "Matches sorted by score"
    }

    // Get total count before pagination
    var $total_matches {
      value = $sorted_matches|count
      description = "Total matching opportunities"
    }

    // Apply pagination
    var $paginated_matches {
      value = $sorted_matches|slice:$input.offset:$input.limit
      description = "Paginated match results"
    }
  }

  response = {
    success: true,
    developer_id: $developer.id,
    developer_name: $developer.name,
    total_matches: $total_matches,
    returned_count: ($paginated_matches|count),
    offset: $input.offset,
    min_match_score: $input.min_match_score,
    matches: $paginated_matches
  }

  history = "inherit"
}
