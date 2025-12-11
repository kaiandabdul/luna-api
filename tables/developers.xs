// Stores developer profiles for matching opportunities
table developers {
  auth = false

  schema {
    // Unique identifier for the developer
    uuid id
  
    // Developer's email address
    email email filters=trim|lower {
      sensitive = true
    }
  
    // Developer's full name
    text name filters=trim
  
    // Array of skills - e.g., TypeScript, React, AI/ML, DevOps
    text[] skills
  
    // Developer's experience level
    enum experience_level {
      values = ["beginner", "intermediate", "advanced", "expert"]
    }
  
    // Array of interests - e.g., AI, Backend, SaaS, Mobile
    text[] interests
  
    // Developer's location - e.g., San Francisco, CA or Remote
    text location? filters=trim
  
    // Whether developer is willing to relocate for opportunities
    bool willing_to_relocate?
  
    // Types of opportunities developer is looking for - e.g., hackathons, jobs, grants, learning
    text[] looking_for
  
    // Timestamp when the profile was created
    timestamp created_at?=now
  
    // Timestamp when the profile was last updated
    timestamp updated_at?=now
  }

  index = [
    {type: "primary", field: [{name: "id"}]}
    {type: "btree|unique", field: [{name: "email", op: "asc"}]}
    {type: "gin", field: [{name: "skills"}]}
    {
      type : "btree"
      field: [{name: "experience_level", op: "asc"}]
    }
    {type: "gin", field: [{name: "interests"}]}
    {type: "btree", field: [{name: "created_at", op: "desc"}]}
  ]
}