query "register" verb=POST {
  description = "Register a new developer profile for personalized opportunity matching."

  input {
    email email filters=trim|lower {
      description = "Developer's email address (must be unique)"
      sensitive = true
    }

    text name filters=trim|min:1|max:200 {
      description = "Developer's full name"
    }

    text[] skills filters=trim {
      description = "Array of skills - e.g., [\"TypeScript\", \"React\", \"Node.js\", \"AI/ML\"]"
    }

    enum experience_level {
      values = ["beginner", "intermediate", "advanced", "expert"]
      description = "Developer's experience level"
    }

    text[] interests filters=trim {
      description = "Array of interests - e.g., [\"AI\", \"SaaS\", \"Backend\"]"
    }

    text location? filters=trim {
      description = "Developer's location - e.g., 'San Francisco, CA' or 'Remote'"
    }

    bool willing_to_relocate?=0 {
      description = "Whether developer is willing to relocate for opportunities"
    }

    text[] looking_for filters=trim {
      description = "Types of opportunities interested in - e.g., [\"hackathons\", \"jobs\", \"grants\", \"learning\"]"
    }
  }

  stack {
    // Check if email already exists
    db.get "developers" {
      field_name = "email"
      field_value = $input.email
      description = "Check if email is already registered"
    } as $existing_developer

    precondition ($existing_developer == null) {
      error_type = "inputerror"
      error = "A developer with this email already exists"
    }

    // Validate skills array is not empty
    precondition (($input.skills|count) > 0) {
      error_type = "inputerror"
      error = "At least one skill is required"
    }

    // Validate interests array is not empty
    precondition (($input.interests|count) > 0) {
      error_type = "inputerror"
      error = "At least one interest is required"
    }

    // Validate looking_for array
    var $valid_looking_for {
      value = ["hackathons", "jobs", "grants", "scholarships", "learning", "competitions"]
      description = "Valid opportunity types"
    }

    // Create the developer profile
    db.add "developers" {
      data = {
        email: $input.email,
        name: $input.name,
        skills: $input.skills,
        experience_level: $input.experience_level,
        interests: $input.interests,
        location: $input.location,
        willing_to_relocate: $input.willing_to_relocate,
        looking_for: $input.looking_for,
        created_at: "now",
        updated_at: "now"
      }
      description = "Create new developer profile"
    } as $new_developer

    debug.log {
      value = "Developer registered: " ~ $input.email ~ " with " ~ ($input.skills|count) ~ " skills"
    }
  }

  response = {
    success: true,
    developer_id: $new_developer.id,
    message: "Profile created successfully"
  }

  history = false
}
