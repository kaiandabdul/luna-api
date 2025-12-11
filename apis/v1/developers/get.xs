query "get" verb=GET {
  description = "Retrieve a developer's profile by ID."

  input {
    uuid developer_id {
      description = "Unique identifier of the developer"
    }
  }

  stack {
    // Get developer profile
    db.get "developers" {
      field_name = "id"
      field_value = $input.developer_id
      description = "Retrieve developer profile"
    } as $developer

    precondition ($developer != null) {
      error_type = "notfound"
      error = "Developer not found"
    }
  }

  response = {
    id: $developer.id,
    email: $developer.email,
    name: $developer.name,
    skills: $developer.skills,
    experience_level: $developer.experience_level,
    interests: $developer.interests,
    location: $developer.location,
    willing_to_relocate: $developer.willing_to_relocate,
    looking_for: $developer.looking_for,
    created_at: $developer.created_at,
    updated_at: $developer.updated_at
  }

  history = "inherit"
}
