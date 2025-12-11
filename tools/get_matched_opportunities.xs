// AI Tool to get opportunities matched to a specific developer's profile.
// Get personalized opportunity recommendations based on a developer's profile.
tool get_matched_opportunities {
  instructions = "Use this tool when you have a developer's ID and want to find opportunities that are the best match for their skills, experience, and interests. The tool returns opportunities ranked by match score (0-100) with explanations of why each opportunity is a good match. You can optionally filter by type and set a minimum match score threshold."

  input {
    // The developer's unique identifier to match opportunities for
    uuid developer_id
  
    // Optional type filter: hackathon, job, grant, scholarship, etc.
    text type? filters=trim
  
    // Minimum match score threshold (default: 50). Higher values return fewer but better matches.
    decimal min_match_score?=50 filters=min:0|max:100
  
    // Maximum number of matches to return (default: 10)
    int limit?=10 filters=min:1|max:25
  }

  stack {
    api.call "" verb=GET {
      api_group = ""
      input = {
        developer_id   : $input.developer_id
        type           : $input.type
        min_match_score: $input.min_match_score
        limit          : $input.limit
      }
    } as $matches
  }

  response = $matches
  history = 100
}