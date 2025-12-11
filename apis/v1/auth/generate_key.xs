query "generate_key" verb=POST {
  description = "Generate a new API key for accessing the Developer Opportunity API. The key is only shown once at creation - save it securely."

  input {
    text name filters=trim|min:1|max:100 {
      description = "A friendly name for the API key (e.g., 'My Hackathon App')"
    }

    int rate_limit?=100 filters=min:10|max:5000 {
      description = "Maximum requests per hour (default: 100, max: 5000)"
    }

    uuid developer_id? {
      description = "Optional developer ID to associate the key with a profile"
    }
  }

  stack {
    // Generate a unique API key with prefix
    var $raw_key {
      value = "sk_dev_" ~ (|uuid|replace:"-":"")
      description = "Generate raw API key with prefix"
    }

    // Hash the key for storage
    var $hashed_key {
      value = $raw_key|sha256
      description = "Hash the API key for secure storage"
    }

    // Validate developer_id if provided
    conditional {
      if ($input.developer_id != null) {
        db.get "developers" {
          field_name = "id"
          field_value = $input.developer_id
          description = "Verify developer exists"
        } as $developer

        precondition ($developer != null) {
          error_type = "inputerror"
          error = "Developer not found with the provided ID"
        }
      }
    }

    // Store the API key
    db.add "api_keys" {
      data = {
        key_hash: $hashed_key,
        developer_id: $input.developer_id,
        name: $input.name,
        rate_limit: $input.rate_limit,
        created_at: "now"
      }
      description = "Create new API key record"
    } as $api_key_record

    debug.log {
      value = "API key generated: " ~ $input.name ~ " with rate limit " ~ $input.rate_limit
    }
  }

  response = {
    success: true,
    api_key: $raw_key,
    id: $api_key_record.id,
    name: $input.name,
    rate_limit: $input.rate_limit,
    message: "Save your API key securely. You won't see it again."
  }

  history = false
}
