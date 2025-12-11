query "track" verb=POST {
  description = "Track when a developer views or applies to an opportunity. Used for analytics and personalization."

  input {
    uuid developer_id {
      description = "ID of the developer"
    }

    uuid opportunity_id {
      description = "ID of the opportunity"
    }

    enum action {
      values = ["viewed", "applied"]
      description = "Action type: 'viewed' or 'applied'"
    }
  }

  stack {
    // Verify developer exists
    db.get "developers" {
      field_name = "id"
      field_value = $input.developer_id
      description = "Verify developer exists"
    } as $developer

    precondition ($developer != null) {
      error_type = "notfound"
      error = "Developer not found"
    }

    // Verify opportunity exists
    db.get "opportunities" {
      field_name = "id"
      field_value = $input.opportunity_id
      description = "Verify opportunity exists"
    } as $opportunity

    precondition ($opportunity != null) {
      error_type = "notfound"
      error = "Opportunity not found"
    }

    // Check if match record exists
    db.query "matches" {
      where = $db.matches.developer_id == $input.developer_id && $db.matches.opportunity_id == $input.opportunity_id
      return = {type: "single"}
      description = "Check for existing match record"
    } as $existing_match

    conditional {
      if ($existing_match != null) {
        // Update existing match record
        var $update_data {
          value = {}
          description = "Data to update"
        }

        conditional {
          if ($input.action == "viewed") {
            var.update $update_data {
              value = {viewed_at: "now"}
            }
          }
          elseif ($input.action == "applied") {
            var.update $update_data {
              value = {applied_at: "now"}
            }

            // Also increment application count on opportunity
            var $new_application_count {
              value = ($opportunity.application_count|first_notnull:0) + 1
            }

            db.edit "opportunities" {
              field_name = "id"
              field_value = $input.opportunity_id
              data = {
                application_count: $new_application_count
              }
              description = "Increment application count"
            } as $updated_opp
          }
        }

        db.edit "matches" {
          field_name = "id"
          field_value = $existing_match.id
          data = $update_data
          description = "Update match record"
        } as $updated_match
      }
      else {
        // Calculate match score for the new record
        function.run "matching/calculate_match_score" {
          input = {
            developer_skills: $developer.skills,
            developer_experience_level: $developer.experience_level,
            developer_interests: $developer.interests,
            developer_location: $developer.location,
            developer_willing_to_relocate: $developer.willing_to_relocate,
            required_skills: $opportunity.required_skills,
            experience_level_required: $opportunity.experience_level_required,
            category: $opportunity.category,
            opportunity_location: $opportunity.location,
            remote_eligible: $opportunity.remote_eligible,
            deadline: $opportunity.deadline
          }
        } as $match_result

        // Create new match record
        var $match_data {
          value = {
            developer_id: $input.developer_id,
            opportunity_id: $input.opportunity_id,
            match_score: $match_result.score,
            reason_matched: $match_result.reasons,
            created_at: "now"
          }
          description = "New match record data"
        }

        conditional {
          if ($input.action == "viewed") {
            var.update $match_data {
              value = $match_data|set:"viewed_at":"now"
            }
          }
          elseif ($input.action == "applied") {
            var.update $match_data {
              value = $match_data|set:"applied_at":"now"
            }

            // Also increment application count on opportunity
            var $new_application_count {
              value = ($opportunity.application_count|first_notnull:0) + 1
            }

            db.edit "opportunities" {
              field_name = "id"
              field_value = $input.opportunity_id
              data = {
                application_count: $new_application_count
              }
              description = "Increment application count"
            } as $updated_opp
          }
        }

        db.add "matches" {
          data = $match_data
          description = "Create match record"
        } as $new_match
      }
    }

    debug.log {
      value = "Action tracked: " ~ $input.action ~ " - Developer: " ~ $developer.email ~ " - Opportunity: " ~ $opportunity.title
    }
  }

  response = {
    success: true,
    message: "Action tracked successfully",
    action: $input.action,
    developer_id: $input.developer_id,
    opportunity_id: $input.opportunity_id
  }

  history = false
}
