// Seed the database with sample opportunities. Use this endpoint to populate the database for demo/testing purposes.
query admin_seed verb=POST {
  input {
    // If true, deletes all existing opportunities before seeding
    bool clear_existing?
  }

  stack {
    function.run "data/seed_opportunities" {
      input = {clear_existing: $input.clear_existing}
    } as $seed_result
  }

  response = $seed_result
  history = false
}