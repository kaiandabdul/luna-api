// Revoke an API key. The key will no longer be usable for authentication.
query auth_revoke_key verb=DELETE {
  input {
    // ID of the API key to revoke
    uuid key_id
  }

  stack {
    // Get the API key
    db.get api_keys {
      field_name = "id"
      field_value = $input.key_id
    } as $api_key
  
    precondition ($api_key != null) {
      error_type = "notfound"
      error = "API key not found"
    }
  
    // Check if already revoked - handle null comparison in code
    var $is_revoked {
      value = false
    }
  
    conditional {
      if ($api_key.revoked_at != null && $api_key.revoked_at != 0) {
        var.update $is_revoked {
          value = true
        }
      }
    }
  
    precondition ($is_revoked == false) {
      error_type = "inputerror"
      error = "API key is already revoked"
    }
  
    // Revoke the key by setting revoked_at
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