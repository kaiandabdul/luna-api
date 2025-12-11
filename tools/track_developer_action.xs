// AI Tool to track when a developer views or applies to an opportunity.
// Track a developer's interaction with an opportunity (view or apply).
tool track_developer_action {
  instructions = "Use this tool to record when a developer views or applies to an opportunity. This helps improve recommendations and provides analytics. Call this after showing an opportunity to a developer or when they indicate they want to apply. The action should be either 'viewed' or 'applied'."

  input {
    // The developer's unique identifier
    uuid developer_id
  
    // The opportunity's unique identifier
    uuid opportunity_id
  
    // The action to track: 'viewed' when the developer sees the opportunity, 'applied' when they apply
    enum action {
      values = ["viewed", "applied"]
    }
  }

  stack {
    api.call "" verb=GET {
      api_group = ""
      input = {
        developer_id  : $input.developer_id
        opportunity_id: $input.opportunity_id
        action        : $input.action
      }
    } as $track_result
  }

  response = $track_result
  history = false
}