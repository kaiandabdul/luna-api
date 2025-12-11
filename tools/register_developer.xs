// AI Tool to register a new developer profile.
// Create a new developer profile with skills, experience, interests, and preferences.
tool register_developer {
  instructions = "Use this tool to register a new developer in the system. You must provide their email, name, at least one skill, experience level (beginner/intermediate/advanced/expert), and at least one interest. Optional fields include location, willing_to_relocate, and looking_for preferences. The tool returns the new developer_id which can be used for matching."

  input {
    // Developer's email address (must be unique)
    text email filters=trim|lower
  
    // Developer's full name
    text name filters=trim
  
    // Array of skills, e.g., ['Python', 'React', 'Node.js']
    text[] skills
  
    // Developer's experience level
    enum experience_level {
      values = ["beginner", "intermediate", "advanced", "expert"]
    }
  
    // Array of interests, e.g., ['AI', 'Backend', 'SaaS']
    text[] interests
  
    // Developer's location, e.g., 'San Francisco, CA' or 'Remote'
    text location? filters=trim
  
    // Whether the developer is willing to relocate for opportunities
    bool willing_to_relocate?
  
    // Types of opportunities interested in: hackathons, jobs, grants, scholarships, learning
    text[] looking_for?
  }

  stack {
    api.call "" verb=GET {
      api_group = ""
      input = {
        email              : $input.email
        name               : $input.name
        skills             : $input.skills
        experience_level   : $input.experience_level
        interests          : $input.interests
        location           : $input.location
        willing_to_relocate: $input.willing_to_relocate
        looking_for        : $input.looking_for
      }
    } as $register_result
  }

  response = $register_result
  history = false
}