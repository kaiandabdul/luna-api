query "seed" verb=POST {
  description = "Seed the database with sample opportunities. Use this endpoint to populate the database for demo/testing purposes."

  input {
    bool clear_existing?=0 {
      description = "If true, deletes all existing opportunities before seeding"
    }
  }

  stack {
    function.run "data/seed_opportunities" {
      input = {
        clear_existing: $input.clear_existing
      }
    } as $seed_result
  }

  response = $seed_result

  history = false
}
