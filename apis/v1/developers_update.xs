// Update a developer's profile. Only provide fields you want to update.
query developers_update verb=PUT {
  input {
    // Unique identifier of the developer to update
    uuid developer_id
  
    // Developer's full name
    text name? filters=trim|min:1|max:200
  
    // Array of skills
    text[] skills? filters=trim
  
    // Developer's experience level
    enum experience_level? {
      values = ["beginner", "intermediate", "advanced", "expert"]
    }
  
    // Array of interests
    text[] interests? filters=trim
  
    // Developer's location
    text location? filters=trim
  
    // Whether developer is willing to relocate
    bool willing_to_relocate?
  
    // Types of opportunities interested in
    text[] looking_for? filters=trim
  }

  stack {
    // Get existing developer
    // Get current developer profile
    db.get developers {
      field_name = "id"
      field_value = $input.developer_id
    } as $developer
  
    precondition ($developer != null) {
      error_type = "notfound"
      error = "Developer not found"
    }
  
    // Track which fields will be updated
    // List of fields that were updated
    var $updated_fields {
      value = []
    }
  
    // Update name if provided
    conditional {
      if ($input.name != null) {
        db.edit developers {
          field_name = "id"
          field_value = $input.developer_id
          data = {name: $input.name, updated_at: "now"}
        } as $name_update
      
        array.push $updated_fields {
          value = "name"
        }
      }
    }
  
    // Update skills if provided
    conditional {
      if ($input.skills != null) {
        precondition (($input.skills|count) > 0) {
          error_type = "inputerror"
          error = "At least one skill is required"
        }
      
        db.edit developers {
          field_name = "id"
          field_value = $input.developer_id
          data = {skills: $input.skills, updated_at: "now"}
        } as $skills_update
      
        array.push $updated_fields {
          value = "skills"
        }
      }
    }
  
    // Update experience_level if provided
    conditional {
      if ($input.experience_level != null) {
        db.edit developers {
          field_name = "id"
          field_value = $input.developer_id
          data = {
            experience_level: $input.experience_level
            updated_at      : "now"
          }
        } as $exp_update
      
        array.push $updated_fields {
          value = "experience_level"
        }
      }
    }
  
    // Update interests if provided
    conditional {
      if ($input.interests != null) {
        precondition (($input.interests|count) > 0) {
          error_type = "inputerror"
          error = "At least one interest is required"
        }
      
        db.edit developers {
          field_name = "id"
          field_value = $input.developer_id
          data = {interests: $input.interests, updated_at: "now"}
        } as $interests_update
      
        array.push $updated_fields {
          value = "interests"
        }
      }
    }
  
    // Update location if provided
    conditional {
      if ($input.location != null) {
        db.edit developers {
          field_name = "id"
          field_value = $input.developer_id
          data = {location: $input.location, updated_at: "now"}
        } as $location_update
      
        array.push $updated_fields {
          value = "location"
        }
      }
    }
  
    // Update willing_to_relocate if provided
    conditional {
      if ($input.willing_to_relocate != null) {
        db.edit developers {
          field_name = "id"
          field_value = $input.developer_id
          data = {
            willing_to_relocate: $input.willing_to_relocate
            updated_at         : "now"
          }
        } as $relocate_update
      
        array.push $updated_fields {
          value = "willing_to_relocate"
        }
      }
    }
  
    // Update looking_for if provided
    conditional {
      if ($input.looking_for != null) {
        db.edit developers {
          field_name = "id"
          field_value = $input.developer_id
          data = {looking_for: $input.looking_for, updated_at: "now"}
        } as $looking_update
      
        array.push $updated_fields {
          value = "looking_for"
        }
      }
    }
  
    debug.log {
      value = "Developer updated: " ~ $developer.email ~ " - fields: " ~ ($updated_fields|join:", ")
    }
  }

  response = {
    success       : true
    message       : "Profile updated successfully"
    updated_fields: $updated_fields
  }

  history = false
}