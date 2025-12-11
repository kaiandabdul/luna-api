// AI Tool to get a developer's profile by ID.
// Retrieve a developer's profile information including skills, interests, and preferences.
tool get_developer_profile {
  instructions = "Use this tool to look up a developer's profile when you need their information for matching or reference. Provide the developer_id and the tool will return their complete profile including skills, experience level, interests, location, and what they're looking for."

  input {
    // The unique identifier of the developer to look up
    uuid developer_id
  }

  stack {
    api.call "" verb=GET {
      api_group = ""
      input = {developer_id: $input.developer_id}
    } as $developer
  }

  response = $developer
  history = 100
}