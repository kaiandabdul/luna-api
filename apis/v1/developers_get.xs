// Retrieve a developer's profile by ID.
query developers_get verb=GET {
  input {
    // Unique identifier of the developer
    uuid developer_id
  }

  stack {
    // Get developer profile
    // Retrieve developer profile
    db.get developers {
      field_name = "id"
      field_value = $input.developer_id
    } as $developer
  
    precondition ($developer != null) {
      error_type = "notfound"
      error = "Developer not found"
    }
  }

  response = {
    id                 : $developer.id
    email              : $developer.email
    name               : $developer.name
    skills             : $developer.skills
    experience_level   : $developer.experience_level
    interests          : $developer.interests
    location           : $developer.location
    willing_to_relocate: $developer.willing_to_relocate
    looking_for        : $developer.looking_for
    created_at         : $developer.created_at
    updated_at         : $developer.updated_at
  }
}