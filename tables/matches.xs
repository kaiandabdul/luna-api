// Tracks which developers have been matched with which opportunities for analytics and audit
table matches {
  auth = false

  schema {
    // Unique identifier for the match record
    uuid id
  
    // ID of the developer
    uuid developer_id {
      table = "developers"
    }
  
    // ID of the opportunity
    uuid opportunity_id {
      table = "opportunities"
    }
  
    // Match score between 0-100
    decimal match_score filters=min:0|max:100
  
    // Array of reasons explaining why this opportunity matched - e.g., Matches 5/6 required skills
    text[] reason_matched
  
    // Timestamp when the developer viewed this opportunity
    timestamp viewed_at?
  
    // Timestamp when the developer applied to this opportunity (nullable)
    timestamp applied_at?
  
    // Timestamp when the match was created
    timestamp created_at?=now
  }

  index = [
    {type: "primary", field: [{name: "id"}]}
    {type: "btree", field: [{name: "developer_id", op: "asc"}]}
    {type: "btree", field: [{name: "opportunity_id", op: "asc"}]}
    {type: "btree", field: [{name: "match_score", op: "desc"}]}
    {type: "btree", field: [{name: "created_at", op: "desc"}]}
    {
      type : "btree|unique"
      field: [
        {name: "developer_id", op: "asc"}
        {name: "opportunity_id", op: "asc"}
      ]
    }
  ]
}