// List all API keys for a developer. Requires developer_id parameter.
query auth_keys verb=GET {
  input {
    // Developer ID to list keys for
    uuid developer_id
  }

  stack {
    // Verify developer exists
    db.get developers {
      field_name = "id"
      field_value = $input.developer_id
    } as $developer
  
    precondition ($developer != null) {
      error_type = "notfound"
      error = "Developer not found"
    }
  
    // Get all API keys for this developer
    db.query api_keys {
      where = $db.api_keys.developer_id == $input.developer_id && $db.api_keys.revoked_at == null
      sort = {api_keys.created_at: "desc"}
      return = {type: "list"}
    } as $api_keys
  
    // Map keys to response format using foreach (hide key_hash)
    var $keys_response {
      value = []
    }
  
    foreach ($api_keys) {
      each as $key {
        var $key_item {
          value = {
            id          : $key.id
            name        : $key.name
            rate_limit  : $key.rate_limit
            last_used_at: $key.last_used_at
            created_at  : $key.created_at
          }
        }
      
        array.push $keys_response {
          value = $key_item
        }
      }
    }
  }

  response = {
    success     : true
    developer_id: $input.developer_id
    keys        : $keys_response
  }
}