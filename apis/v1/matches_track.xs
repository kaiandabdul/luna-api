// Track when a developer views or applies to an opportunity. Used for analytics and personalization.
query matches_track verb=POST {
  input {
    // ID of the developer
    uuid developer_id
  
    // ID of the opportunity
    uuid opportunity_id
  
    // Action type: 'viewed' or 'applied'
    enum action {
      values = ["viewed", "applied"]
    }
  }

  stack {
    // Verify developer exists
    // Verify developer exists
    db.get developers {
      field_name = "id"
      field_value = $input.developer_id
    } as $developer
  
    precondition ($developer != null) {
      error_type = "notfound"
      error = "Developer not found"
    }
  
    // Verify opportunity exists
    // Verify opportunity exists
    db.get opportunities {
      field_name = "id"
      field_value = $input.opportunity_id
    } as $opportunity
  
    precondition ($opportunity != null) {
      error_type = "notfound"
      error = "Opportunity not found"
    }
  
    // Check if match record exists
    // Check for existing match record
    db.query matches {
      where = $db.matches.developer_id == $input.developer_id && $db.matches.opportunity_id == $input.opportunity_id
      return = {type: "single"}
    } as $existing_match
  
    conditional {
      if ($existing_match != null) {
        // Update existing match record based on action
        conditional {
          if ($input.action == "viewed") {
            // Update viewed timestamp
            db.edit matches {
              field_name = "id"
              field_value = $existing_match.id
              data = {viewed_at: "now"}
            } as $updated_match
          }
        
          elseif ($input.action == "applied") {
            // Update applied timestamp
            db.edit matches {
              field_name = "id"
              field_value = $existing_match.id
              data = {applied_at: "now"}
            } as $updated_match
          
            // Increment application count on opportunity
            // Increment application count
            db.edit opportunities {
              field_name = "id"
              field_value = $input.opportunity_id
              data = {
                application_count: ($opportunity.application_count|first_notnull:0) + 1
              }
            } as $updated_opp
          }
        }
      }
    
      else {
        // Calculate match score for the new record
        function.run "matching/calculate_match_score" {
          input = {
            developer_skills             : $developer.skills
            developer_experience_level   : $developer.experience_level
            developer_interests          : $developer.interests
            developer_location           : $developer.location
            developer_willing_to_relocate: $developer.willing_to_relocate
            required_skills              : $opportunity.required_skills
            experience_level_required    : $opportunity.experience_level_required
            category                     : $opportunity.category
            opportunity_location         : $opportunity.location
            remote_eligible              : $opportunity.remote_eligible
            deadline                     : $opportunity.deadline
          }
        } as $match_result
      
        // Create new match record based on action
        conditional {
          if ($input.action == "viewed") {
            // Create match record with viewed
            db.add matches {
              data = {
                developer_id  : $input.developer_id
                opportunity_id: $input.opportunity_id
                match_score   : $match_result.score
                reason_matched: $match_result.reasons
                viewed_at     : "now"
                created_at    : "now"
              }
            } as $new_match
          }
        
          elseif ($input.action == "applied") {
            // Create match record with applied
            db.add matches {
              data = {
                developer_id  : $input.developer_id
                opportunity_id: $input.opportunity_id
                match_score   : $match_result.score
                reason_matched: $match_result.reasons
                applied_at    : "now"
                created_at    : "now"
              }
            } as $new_match
          
            // Increment application count on opportunity
            // Increment application count
            db.edit opportunities {
              field_name = "id"
              field_value = $input.opportunity_id
              data = {
                application_count: ($opportunity.application_count|first_notnull:0) + 1
              }
            } as $updated_opp
          }
        }
      }
    }
  
    debug.log {
      value = "Action tracked: " ~ $input.action ~ " - Developer: " ~ $developer.email ~ " - Opportunity: " ~ $opportunity.title
    }
  }

  response = {
    success       : true
    message       : "Action tracked successfully"
    action        : $input.action
    developer_id  : $input.developer_id
    opportunity_id: $input.opportunity_id
  }

  history = false
}