// Stores all opportunities including hackathons, jobs, grants, scholarships, and learning resources
table opportunities {
  auth = false

  schema {
    // Unique identifier for the opportunity
    uuid id
  
    // Title of the opportunity
    text title filters=trim
  
    // Type of opportunity
    enum type {
      values = [
        "hackathon"
        "job"
        "grant"
        "scholarship"
        "learning_resource"
        "competition"
      ]
    
    }
  
    // Detailed description of the opportunity
    text description filters=trim
  
    // Array of required skills for the opportunity
    text[] required_skills
  
    // Minimum experience level required
    enum experience_level_required {
      values = ["beginner", "intermediate", "advanced", "expert", "any"]
    }
  
    // Categories the opportunity belongs to - e.g., AI, Backend, Web3
    text[] category
  
    // Location of the opportunity - e.g., Remote, New York, NY
    text location? filters=trim
  
    // Whether the opportunity allows remote participation
    bool remote_eligible?
  
    // Application or registration deadline
    timestamp deadline?
  
    // Prize pool amount if applicable (nullable)
    decimal prize_pool? filters=min:0
  
    // URL to apply or learn more about the opportunity
    text application_url filters=trim
  
    // Source of the opportunity data
    enum source {
      values = [
        "dev_community"
        "twitter_hackathons"
        "github_jobs"
        "producthunt"
        "external_api"
        "manual"
        "remoteok"
      ]
    
    }
  
    // Number of times this opportunity has been viewed
    int view_count? filters=min:0
  
    // Number of applications/clicks to apply
    int application_count? filters=min:0
  
    // Timestamp when the opportunity was added
    timestamp created_at?=now
  
    // Timestamp when the opportunity was last updated
    timestamp updated_at?=now
  
    // Timestamp when the opportunity should be archived
    timestamp expires_at?
  }

  index = [
    {type: "primary", field: [{name: "id"}]}
    {type: "btree", field: [{name: "type", op: "asc"}]}
    {type: "gin", field: [{name: "required_skills"}]}
    {
      type : "btree"
      field: [{name: "experience_level_required", op: "asc"}]
    }
    {type: "gin", field: [{name: "category"}]}
    {type: "btree", field: [{name: "deadline", op: "asc"}]}
    {
      type : "btree"
      field: [{name: "remote_eligible", op: "asc"}]
    }
    {type: "btree", field: [{name: "source", op: "asc"}]}
    {type: "btree", field: [{name: "created_at", op: "desc"}]}
    {type: "btree", field: [{name: "expires_at", op: "asc"}]}
    {type: "btree", field: [{name: "view_count", op: "desc"}]}
  ]
}