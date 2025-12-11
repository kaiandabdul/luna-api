table "matches" {
  description = "Tracks which developers have been matched with which opportunities for analytics and audit"
  auth = false
  schema {
    uuid id {
      description = "Unique identifier for the match record"
    }

    uuid developer_id {
      table = "developers"
      description = "ID of the developer"
    }

    uuid opportunity_id {
      table = "opportunities"
      description = "ID of the opportunity"
    }

    decimal match_score filters=min:0|max:100 {
      description = "Match score between 0-100"
    }

    text[] reason_matched {
      description = "Array of reasons explaining why this opportunity matched - e.g., Matches 5/6 required skills"
    }

    timestamp viewed_at? {
      description = "Timestamp when the developer viewed this opportunity"
    }

    timestamp applied_at? {
      description = "Timestamp when the developer applied to this opportunity (nullable)"
    }

    timestamp created_at?=now {
      description = "Timestamp when the match was created"
    }
  }

  index = [
    {type: "primary", field: [{name: "id"}]}
    {type: "btree", field: [{name: "developer_id", op: "asc"}]}
    {type: "btree", field: [{name: "opportunity_id", op: "asc"}]}
    {type: "btree", field: [{name: "match_score", op: "desc"}]}
    {type: "btree", field: [{name: "created_at", op: "desc"}]}
    {
      type: "btree|unique"
      field: [{name: "developer_id", op: "asc"}, {name: "opportunity_id", op: "asc"}]
    }
  ]
}
