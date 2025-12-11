// Stores API keys for authentication and rate limiting
table api_keys {
  auth = false

  schema {
    // Unique identifier for the API key
    uuid id
  
    // Hashed API key (the actual key is only shown once at creation)
    text key_hash {
      sensitive = true
    }
  
    // ID of the developer who owns this key (null for public keys)
    uuid developer_id? {
      table = "developers"
    }
  
    // User-friendly name for the API key
    text name filters=trim
  
    // Maximum requests per hour for this key
    int rate_limit?=100 filters=min:1
  
    // Timestamp when the key was last used
    timestamp last_used_at?
  
    // Timestamp when the key was created
    timestamp created_at?=now
  
    // Timestamp when the key was revoked (null if active)
    timestamp revoked_at?
  }

  index = [
    {type: "primary", field: [{name: "id"}]}
    {
      type : "btree|unique"
      field: [{name: "key_hash", op: "asc"}]
    }
    {type: "btree", field: [{name: "developer_id", op: "asc"}]}
    {type: "btree", field: [{name: "created_at", op: "desc"}]}
    {type: "btree", field: [{name: "revoked_at", op: "asc"}]}
  ]
}