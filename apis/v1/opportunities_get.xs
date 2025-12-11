// Get detailed information about a specific opportunity.
query opportunities_get verb=GET {
  input {
    // Unique identifier of the opportunity
    uuid opportunity_id
  
    // Whether to increment the view count (default: true)
    bool increment_views?=true
  }

  stack {
    // Get opportunity
    // Retrieve opportunity details
    db.get opportunities {
      field_name = "id"
      field_value = $input.opportunity_id
    } as $opportunity
  
    precondition ($opportunity != null) {
      error_type = "notfound"
      error = "Opportunity not found"
    }
  
    // Increment view count if requested
    conditional {
      if ($input.increment_views) {
        var $new_view_count {
          value = ($opportunity.view_count|first_notnull:0) + 1
        }
      
        // Increment view count
        db.edit opportunities {
          field_name = "id"
          field_value = $input.opportunity_id
          data = {view_count: $new_view_count}
        } as $updated_opp
      }
    }
  }

  response = {
    id                       : $opportunity.id
    title                    : $opportunity.title
    type                     : $opportunity.type
    description              : $opportunity.description
    required_skills          : $opportunity.required_skills
    experience_level_required: $opportunity.experience_level_required
    category                 : $opportunity.category
    location                 : $opportunity.location
    remote_eligible          : $opportunity.remote_eligible
    deadline                 : $opportunity.deadline
    prize_pool               : $opportunity.prize_pool
    application_url          : $opportunity.application_url
    source                   : $opportunity.source
    view_count               : $opportunity.view_count|first_notnull:0
    created_at               : $opportunity.created_at
    updated_at               : $opportunity.updated_at
    expires_at               : $opportunity.expires_at
  }
}