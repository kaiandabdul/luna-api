query "update" verb=PUT {
  description = "Update a developer's profile. Only provide fields you want to update."

  input {
    uuid developer_id {
      description = "Unique identifier of the developer to update"
    }

    text name? filters=trim|min:1|max:200 {
      description = "Developer's full name"
    }

    text[] skills? filters=trim {
      description = "Array of skills"
    }

    enum experience_level? {
      values = ["beginner", "intermediate", "advanced", "expert"]
      description = "Developer's experience level"
    }

    text[] interests? filters=trim {
      description = "Array of interests"
    }

    text location? filters=trim {
      description = "Developer's location"
    }

    bool willing_to_relocate? {
      description = "Whether developer is willing to relocate"
    }

    text[] looking_for? filters=trim {
      description = "Types of opportunities interested in"
    }
  }

  stack {
    // Get existing developer
    db.get "developers" {
      field_name = "id"
      field_value = $input.developer_id
      description = "Get current developer profile"
    } as $developer

    precondition ($developer != null) {
      error_type = "notfound"
      error = "Developer not found"
    }

    // Build update data object with only provided fields
    var $update_data {
      value = {
        updated_at: "now"
      }
      description = "Data to update"
    }

    var $updated_fields {
      value = []
      description = "List of fields that were updated"
    }

    // Check each optional field and add to update if provided
    conditional {
      if ($input.name != null) {
        var.update $update_data {
          value = $update_data|set:"name":$input.name
        }
        array.push $updated_fields {
          value = "name"
        }
      }
    }

    conditional {
      if ($input.skills != null) {
        precondition (($input.skills|count) > 0) {
          error_type = "inputerror"
          error = "At least one skill is required"
        }
        var.update $update_data {
          value = $update_data|set:"skills":$input.skills
        }
        array.push $updated_fields {
          value = "skills"
        }
      }
    }

    conditional {
      if ($input.experience_level != null) {
        var.update $update_data {
          value = $update_data|set:"experience_level":$input.experience_level
        }
        array.push $updated_fields {
          value = "experience_level"
        }
      }
    }

    conditional {
      if ($input.interests != null) {
        precondition (($input.interests|count) > 0) {
          error_type = "inputerror"
          error = "At least one interest is required"
        }
        var.update $update_data {
          value = $update_data|set:"interests":$input.interests
        }
        array.push $updated_fields {
          value = "interests"
        }
      }
    }

    conditional {
      if ($input.location != null) {
        var.update $update_data {
          value = $update_data|set:"location":$input.location
        }
        array.push $updated_fields {
          value = "location"
        }
      }
    }

    conditional {
      if ($input.willing_to_relocate != null) {
        var.update $update_data {
          value = $update_data|set:"willing_to_relocate":$input.willing_to_relocate
        }
        array.push $updated_fields {
          value = "willing_to_relocate"
        }
      }
    }

    conditional {
      if ($input.looking_for != null) {
        var.update $update_data {
          value = $update_data|set:"looking_for":$input.looking_for
        }
        array.push $updated_fields {
          value = "looking_for"
        }
      }
    }

    // Update the developer
    db.edit "developers" {
      field_name = "id"
      field_value = $input.developer_id
      data = $update_data
      description = "Update developer profile"
    } as $updated_developer

    debug.log {
      value = "Developer updated: " ~ $developer.email ~ " - fields: " ~ ($updated_fields|join:", ")
    }
  }

  response = {
    success: true,
    message: "Profile updated successfully",
    updated_fields: $updated_fields
  }

  history = false
}
