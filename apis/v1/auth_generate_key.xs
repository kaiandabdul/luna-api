// Generate a new API key for accessing the Developer Opportunity API. The key is only shown once at creation - save it securely.
query auth_generate_key verb=POST {
  input {
    // A friendly name for the API key (e.g., 'My Hackathon App')
    text name filters=trim|min:1|max:100
  
    // Maximum requests per hour (default: 100, max: 5000)
    int rate_limit?=100 filters=min:10|max:5000
  
    // Optional developer ID to associate the key with a profile
    uuid developer_id?
  }

  stack {
    // Generate a unique API key with prefix
    // Generate raw API key with prefix
    var $raw_key {
      value = "sk_dev_" ~ (|uuid|replace:"-":"")
    }
  
    // Hash the key for storage
    // Hash the API key for secure storage
    var $hashed_key {
      value = $raw_key|sha256
    }
  
    // Validate developer_id if provided
    conditional {
      if ($input.developer_id != null) {
        // Verify developer exists
        db.get developers {
          field_name = "id"
          field_value = $input.developer_id
        } as $developer
      
        precondition ($developer != null) {
          error_type = "inputerror"
          error = "Developer not found with the provided ID"
        }
      }
    }
  
    // Ensure developer_id is null if empty/not provided (prevents empty string to UUID error)
    var $safe_developer_id {
      value = $input.developer_id|first_notempty:null
    }
  
    // Store the API key - developer_id can be null for public keys
    db.add api_keys {
      data = {
        key_hash    : $hashed_key
        developer_id: $safe_developer_id
        name        : $input.name
        rate_limit  : $input.rate_limit
        created_at  : "now"
      }
    } as $api_key_record
  
    debug.log {
      value = "API key generated: " ~ $input.name ~ " with rate limit " ~ $input.rate_limit
    }
  }

  response = {
    success   : true
    api_key   : $raw_key
    id        : $api_key_record.id
    name      : $input.name
    rate_limit: $input.rate_limit
    message   : "Save your API key securely. You won't see it again."
  }

  history = false
}