query "keys" verb=GET {
  description = "List all API keys for a developer. Requires developer_id parameter."

  input {
    uuid developer_id {
      description = "Developer ID to list keys for"
    }
  }

  stack {
    // Verify developer exists
    db.get "developers" {
      field_name = "id"
      field_value = $input.developer_id
      description = "Verify developer exists"
    } as $developer

    precondition ($developer != null) {
      error_type = "notfound"
      error = "Developer not found"
    }

    // Get all API keys for this developer
    db.query "api_keys" {
      where = $db.api_keys.developer_id == $input.developer_id && $db.api_keys.revoked_at == null
      sort = {api_keys.created_at: "desc"}
      return = {type: "list"}
      description = "Get all active API keys for developer"
    } as $api_keys

    // Map keys to response format (hide key_hash)
    var $keys_response {
      value = $api_keys|map:{
        id: $$.id,
        name: $$.name,
        rate_limit: $$.rate_limit,
        last_used_at: $$.last_used_at,
        created_at: $$.created_at
      }
      description = "Format keys for response"
    }
  }

  response = {
    success: true,
    developer_id: $input.developer_id,
    keys: $keys_response
  }

  history = "inherit"
}
