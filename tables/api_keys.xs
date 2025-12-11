table "api_keys" {
  description = "Stores API keys for authentication and rate limiting"
  auth = false
  schema {
    uuid id {
      description = "Unique identifier for the API key"
    }

    text key_hash {
      description = "Hashed API key (the actual key is only shown once at creation)"
      sensitive = true
    }

    uuid developer_id? {
      table = "developers"
      description = "ID of the developer who owns this key (null for public keys)"
    }

    text name filters=trim {
      description = "User-friendly name for the API key"
    }

    int rate_limit?=100 filters=min:1 {
      description = "Maximum requests per hour for this key"
    }

    timestamp last_used_at? {
      description = "Timestamp when the key was last used"
    }

    timestamp created_at?=now {
      description = "Timestamp when the key was created"
    }

    timestamp revoked_at? {
      description = "Timestamp when the key was revoked (null if active)"
    }
  }

  index = [
    {type: "primary", field: [{name: "id"}]}
    {type: "btree|unique", field: [{name: "key_hash", op: "asc"}]}
    {type: "btree", field: [{name: "developer_id", op: "asc"}]}
    {type: "btree", field: [{name: "created_at", op: "desc"}]}
    {type: "btree", field: [{name: "revoked_at", op: "asc"}]}
  ]
}
