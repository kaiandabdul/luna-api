// Register a new developer profile for personalized opportunity matching.
query developers_register verb=POST {
  input {
    // Developer's email address (must be unique)
    email email filters=trim|lower {
      sensitive = true
    }
  
    // Developer's full name
    text name filters=trim|min:1|max:200
  
    // Array of skills - e.g., ["TypeScript", "React", "Node.js", "AI/ML"]
    text[] skills filters=trim
  
    // Developer's experience level
    enum experience_level {
      values = ["beginner", "intermediate", "advanced", "expert"]
    }
  
    // Array of interests - e.g., ["AI", "SaaS", "Backend"]
    text[] interests filters=trim
  
    // Developer's location - e.g., 'San Francisco, CA' or 'Remote'
    text location? filters=trim
  
    // Whether developer is willing to relocate for opportunities
    bool willing_to_relocate?
  
    // Types of opportunities interested in - e.g., ["hackathons", "jobs", "grants", "learning"]
    text[] looking_for? filters=trim
  }

  stack {
    // Check if email already exists
    // Check if email is already registered
    db.get developers {
      field_name = "email"
      field_value = $input.email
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
    // Valid opportunity types
    var $valid_looking_for {
      value = [
        "hackathons"
        "jobs"
        "grants"
        "scholarships"
        "learning"
        "competitions"
      ]
    }
  
    // Create the developer profile
    // Create new developer profile
    db.add developers {
      data = {
        email              : $input.email
        name               : $input.name
        skills             : $input.skills
        experience_level   : $input.experience_level
        interests          : $input.interests
        location           : $input.location
        willing_to_relocate: $input.willing_to_relocate
        looking_for        : $input.looking_for
        created_at         : "now"
        updated_at         : "now"
      }
    } as $new_developer
  
    debug.log {
      value = "Developer registered: " ~ $input.email ~ " with " ~ ($input.skills|count) ~ " skills"
    }
  }

  response = {
    success     : true
    developer_id: $new_developer.id
    message     : "Profile created successfully"
  }

  history = false
}