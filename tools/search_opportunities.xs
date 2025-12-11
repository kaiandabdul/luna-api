// AI Tool to search for developer opportunities with filters.
// Search for hackathons, jobs, grants, and other developer opportunities with optional filters.
tool search_opportunities {
  instructions = "Use this tool to find developer opportunities. You can filter by type (hackathon, job, grant, scholarship, learning_resource, competition), skills (comma-separated), experience level (beginner, intermediate, advanced, expert), and location. If you have a developer_id, include it to get personalized match scores. Returns a list of opportunities sorted by relevance."

  input {
    // Opportunity type filter: hackathon, job, grant, scholarship, learning_resource, competition. Can be comma-separated for multiple.
    text type? filters=trim
  
    // Comma-separated list of skills to filter by, e.g., 'Python,React,AI'
    text skills? filters=trim
  
    // Experience level filter: beginner, intermediate, advanced, expert
    text experience_level? filters=trim
  
    // Location filter, e.g., 'Remote' or 'San Francisco'
    text location? filters=trim
  
    // Set to true to only show remote-eligible opportunities
    bool remote_only?
  
    // Optional developer ID to enable personalized matching with match scores
    uuid developer_id?
  
    // Maximum number of results to return (default: 10)
    int limit?=10 filters=min:1|max:50
  }

  stack {
    // Call the search API with inline object
    api.call "" verb=GET {
      api_group = ""
      input = {
        type            : $input.type
        skills          : $input.skills
        experience_level: $input.experience_level
        location        : $input.location
        remote_only     : $input.remote_only
        developer_id    : $input.developer_id
        limit           : $input.limit
      }
    } as $search_result
  }

  response = $search_result
  history = 100
}