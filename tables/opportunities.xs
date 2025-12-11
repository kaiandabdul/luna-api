table "opportunities" {
  description = "Stores all opportunities including hackathons, jobs, grants, scholarships, and learning resources"
  auth = false
  schema {
    uuid id {
      description = "Unique identifier for the opportunity"
    }

    text title filters=trim {
      description = "Title of the opportunity"
    }

    enum type {
      values = ["hackathon", "job", "grant", "scholarship", "learning_resource", "competition"]
      description = "Type of opportunity"
    }

    text description filters=trim {
      description = "Detailed description of the opportunity"
    }

    text[] required_skills {
      description = "Array of required skills for the opportunity"
    }

    enum experience_level_required {
      values = ["beginner", "intermediate", "advanced", "expert", "any"]
      description = "Minimum experience level required"
    }

    text[] category {
      description = "Categories the opportunity belongs to - e.g., AI, Backend, Web3"
    }

    text location? filters=trim {
      description = "Location of the opportunity - e.g., Remote, New York, NY"
    }

    bool remote_eligible?=0 {
      description = "Whether the opportunity allows remote participation"
    }

    timestamp deadline? {
      description = "Application or registration deadline"
    }

    decimal prize_pool? filters=min:0 {
      description = "Prize pool amount if applicable (nullable)"
    }

    text application_url filters=trim {
      description = "URL to apply or learn more about the opportunity"
    }

    enum source {
      values = ["dev_community", "twitter_hackathons", "github_jobs", "producthunt", "external_api", "manual"]
      description = "Source of the opportunity data"
    }

    int view_count?=0 filters=min:0 {
      description = "Number of times this opportunity has been viewed"
    }

    int application_count?=0 filters=min:0 {
      description = "Number of applications/clicks to apply"
    }

    timestamp created_at?=now {
      description = "Timestamp when the opportunity was added"
    }

    timestamp updated_at?=now {
      description = "Timestamp when the opportunity was last updated"
    }

    timestamp expires_at? {
      description = "Timestamp when the opportunity should be archived"
    }
  }

  index = [
    {type: "primary", field: [{name: "id"}]}
    {type: "btree", field: [{name: "type", op: "asc"}]}
    {type: "gin", field: [{name: "required_skills"}]}
    {type: "btree", field: [{name: "experience_level_required", op: "asc"}]}
    {type: "gin", field: [{name: "category"}]}
    {type: "btree", field: [{name: "deadline", op: "asc"}]}
    {type: "btree", field: [{name: "remote_eligible", op: "asc"}]}
    {type: "btree", field: [{name: "source", op: "asc"}]}
    {type: "btree", field: [{name: "created_at", op: "desc"}]}
    {type: "btree", field: [{name: "expires_at", op: "asc"}]}
    {type: "btree", field: [{name: "view_count", op: "desc"}]}
  ]
}
