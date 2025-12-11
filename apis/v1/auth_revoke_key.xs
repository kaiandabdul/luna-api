// Revoke an API key. The key will no longer be usable for authentication.
query auth_revoke_key verb=DELETE {
  input {
    // ID of the API key to revoke
    uuid key_id
  
    // Optional developer ID for ownership verification
    uuid developer_id?
  }

  stack {
    // Get the API key
    // Get API key record
    db.get api_keys {
      field_name = "id"
      field_value = $input.key_id
    } as $api_key
  
    precondition ($api_key != null) {
      error_type = "notfound"
      error = "API key not found"
    }
  
    precondition ($api_key.revoked_at == null) {
      error_type = "inputerror"
      error = "API key is already revoked"
    }
  
    // If developer_id provided, verify ownership
    conditional {
      if ($input.developer_id != null) {
        precondition ($api_key.developer_id == $input.developer_id) {
          error_type = "accessdenied"
          error = "You do not have permission to revoke this API key"
        }
      }
    }
  
    // Revoke the key by setting revoked_at
    // Mark API key as revoked
    db.edit api_keys {
      field_name = "id"
      field_value = $input.key_id
      data = {revoked_at: "now"}
    } as $updated_key
  
    debug.log {
      value = "API key revoked: " ~ $api_key.name
    }
  }

  response = {
    success: true
    message: "API key revoked successfully"
    key_id : $input.key_id
  }

  history = false
}