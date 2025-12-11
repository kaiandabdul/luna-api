table "developers" {
  description = "Stores developer profiles for matching opportunities"
  auth = false
  schema {
    uuid id {
      description = "Unique identifier for the developer"
    }

    email email filters=trim|lower {
      description = "Developer's email address"
      sensitive = true
    }

    text name filters=trim {
      description = "Developer's full name"
    }

    text[] skills {
      description = "Array of skills - e.g., TypeScript, React, AI/ML, DevOps"
    }

    enum experience_level {
      values = ["beginner", "intermediate", "advanced", "expert"]
      description = "Developer's experience level"
    }

    text[] interests {
      description = "Array of interests - e.g., AI, Backend, SaaS, Mobile"
    }

    text location? filters=trim {
      description = "Developer's location - e.g., San Francisco, CA or Remote"
    }

    bool willing_to_relocate?=0 {
      description = "Whether developer is willing to relocate for opportunities"
    }

    text[] looking_for {
      description = "Types of opportunities developer is looking for - e.g., hackathons, jobs, grants, learning"
    }

    timestamp created_at?=now {
      description = "Timestamp when the profile was created"
    }

    timestamp updated_at?=now {
      description = "Timestamp when the profile was last updated"
    }
  }

  index = [
    {type: "primary", field: [{name: "id"}]}
    {type: "btree|unique", field: [{name: "email", op: "asc"}]}
    {type: "gin", field: [{name: "skills"}]}
    {type: "btree", field: [{name: "experience_level", op: "asc"}]}
    {type: "gin", field: [{name: "interests"}]}
    {type: "btree", field: [{name: "created_at", op: "desc"}]}
  ]
}
