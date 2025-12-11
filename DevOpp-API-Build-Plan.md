# Developer Opportunity Aggregator API - Complete Build Plan

**Project**: Xano AI-Powered Backend Challenge Submission  
**Deadline**: December 14, 2025, 11:59 PM PST  
**Track**: Production-Ready Public API  
**Status**: Ready for Claude Code implementation

---

## 1. PROJECT OVERVIEW

### API Purpose
A searchable, intelligent API that aggregates and matches tech opportunities (hackathons, scholarships, grants, job listings, learning resources) to developers based on their skills, experience level, and interests. The API uses AI-driven matching logic to rank opportunities by relevance.

### Core Value Proposition
- **Saves developers time**: No more searching 10+ platforms
- **Intelligent matching**: AI ranks opportunities by fit
- **Comprehensive coverage**: Hackathons, jobs, grants, learning resources in one API
- **Developer-first**: Simple, well-documented REST API with OpenAPI spec

---

## 2. DATABASE SCHEMA

### Table: `developers`
Stores developer profiles for matching.

```
Fields:
- id (UUID, primary key)
- email (string, unique)
- name (string)
- skills (array of strings) - e.g., ["TypeScript", "React", "AI/ML", "DevOps"]
- experience_level (enum: "beginner", "intermediate", "advanced", "expert")
- interests (array of strings) - e.g., ["AI", "Backend", "SaaS", "Mobile"]
- location (string) - e.g., "San Francisco, CA" or "Remote"
- willing_to_relocate (boolean)
- looking_for (array of strings) - e.g., ["hackathons", "jobs", "grants", "learning"]
- created_at (timestamp)
- updated_at (timestamp)
```

### Table: `opportunities`
Stores all opportunities (hackathons, jobs, grants, etc.).

```
Fields:
- id (UUID, primary key)
- title (string)
- type (enum: "hackathon", "job", "grant", "scholarship", "learning_resource", "competition")
- description (text)
- required_skills (array of strings)
- experience_level_required (enum: "beginner", "intermediate", "advanced", "expert", "any")
- category (array of strings) - e.g., ["AI", "Backend", "Web3"]
- location (string) - e.g., "Remote", "New York, NY", "US-based"
- remote_eligible (boolean)
- deadline (timestamp)
- prize_pool (decimal, nullable)
- application_url (string)
- source (enum: "dev_community", "twitter_hackathons", "github_jobs", "producthunt", "external_api", "manual")
- relevance_score (decimal, 0-100) - calculated dynamically based on match
- created_at (timestamp)
- updated_at (timestamp)
- expires_at (timestamp) - for automatic archival
```

### Table: `matches`
Tracks which developers have been matched with which opportunities (for analytics/audit).

```
Fields:
- id (UUID, primary key)
- developer_id (UUID, foreign key)
- opportunity_id (UUID, foreign key)
- match_score (decimal, 0-100)
- reason_matched (array of strings) - e.g., ["Matches 5/6 required skills", "Experience level perfect fit"]
- viewed_at (timestamp)
- applied_at (timestamp, nullable)
- created_at (timestamp)
```

### Table: `api_keys`
For authentication and rate limiting.

```
Fields:
- id (UUID, primary key)
- key (string, unique, hashed)
- developer_id (UUID, foreign key) - null if public key
- name (string)
- rate_limit (integer) - requests per hour
- last_used_at (timestamp)
- created_at (timestamp)
- revoked_at (timestamp, nullable)
```

---

## 3. API ENDPOINTS

### Authentication
All endpoints require an API key in the header:
```
Authorization: Bearer YOUR_API_KEY
```

---

### 3.1 Developer Profile Endpoints

#### `POST /v1/developers/register`
**Purpose**: Register a developer profile for personalized matching.

**Request Body**:
```json
{
  "email": "dev@example.com",
  "name": "Alex Chen",
  "skills": ["TypeScript", "React", "Node.js", "AI/ML"],
  "experience_level": "advanced",
  "interests": ["AI", "SaaS", "Backend"],
  "location": "San Francisco, CA",
  "willing_to_relocate": false,
  "looking_for": ["hackathons", "jobs"]
}
```

**Response** (201):
```json
{
  "success": true,
  "developer_id": "uuid-12345",
  "message": "Profile created successfully"
}
```

---

#### `GET /v1/developers/{developer_id}`
**Purpose**: Retrieve a developer's profile.

**Response** (200):
```json
{
  "id": "uuid-12345",
  "email": "dev@example.com",
  "name": "Alex Chen",
  "skills": ["TypeScript", "React", "Node.js", "AI/ML"],
  "experience_level": "advanced",
  "interests": ["AI", "SaaS", "Backend"],
  "location": "San Francisco, CA",
  "willing_to_relocate": false,
  "looking_for": ["hackathons", "jobs"],
  "created_at": "2025-12-10T15:00:00Z"
}
```

---

#### `PUT /v1/developers/{developer_id}`
**Purpose**: Update a developer's profile.

**Request Body**: Any fields from POST /developers/register

**Response** (200):
```json
{
  "success": true,
  "message": "Profile updated successfully",
  "updated_fields": ["skills", "interests"]
}
```

---

### 3.2 Opportunity Search Endpoints

#### `GET /v1/opportunities/search`
**Purpose**: Search and filter opportunities with optional smart matching.

**Query Parameters**:
```
type=hackathon,job,grant (comma-separated, optional)
skills=TypeScript,AI (comma-separated, optional)
experience_level=advanced (optional)
location=Remote (optional)
deadline_before=2025-12-31 (ISO 8601, optional)
deadline_after=2025-12-10 (ISO 8601, optional)
sort_by=deadline,relevance (optional, default: relevance)
limit=20 (optional, default: 20, max: 100)
offset=0 (optional, for pagination)
developer_id=uuid-12345 (optional, enables smart matching)
```

**Response** (200):
```json
{
  "success": true,
  "total_count": 45,
  "returned_count": 20,
  "offset": 0,
  "opportunities": [
    {
      "id": "opp-uuid-001",
      "title": "AI Hackathon 2025",
      "type": "hackathon",
      "description": "Build AI-powered applications...",
      "required_skills": ["Python", "AI/ML"],
      "experience_level_required": "intermediate",
      "category": ["AI", "Backend"],
      "location": "Remote",
      "remote_eligible": true,
      "deadline": "2025-12-14T23:59:59Z",
      "prize_pool": 5000,
      "application_url": "https://example.com/apply",
      "source": "dev_community",
      "match_score": 92,
      "match_reasons": [
        "Matches 3/4 required skills (TypeScript, Python, AI/ML)",
        "Experience level is perfect fit (Advanced)",
        "Aligns with 2/3 interests (AI, Backend)"
      ]
    },
    {
      "id": "opp-uuid-002",
      "title": "Backend Engineer - Remote",
      "type": "job",
      "description": "Senior backend role...",
      "required_skills": ["TypeScript", "Node.js", "PostgreSQL"],
      "experience_level_required": "advanced",
      "category": ["Backend"],
      "location": "Remote",
      "remote_eligible": true,
      "deadline": "2025-12-20T23:59:59Z",
      "prize_pool": null,
      "application_url": "https://example.com/jobs/123",
      "source": "github_jobs",
      "match_score": 88,
      "match_reasons": [
        "Matches 2/3 required skills (TypeScript, Node.js)",
        "Experience level matches (Advanced)",
        "Role aligns with Backend interest"
      ]
    }
  ]
}
```

---

#### `GET /v1/opportunities/{opportunity_id}`
**Purpose**: Get detailed information about a specific opportunity.

**Response** (200):
```json
{
  "id": "opp-uuid-001",
  "title": "AI Hackathon 2025",
  "type": "hackathon",
  "description": "Build innovative AI-powered applications in 48 hours...",
  "required_skills": ["Python", "AI/ML"],
  "experience_level_required": "intermediate",
  "category": ["AI", "Backend"],
  "location": "Remote",
  "remote_eligible": true,
  "deadline": "2025-12-14T23:59:59Z",
  "prize_pool": 5000,
  "application_url": "https://example.com/apply",
  "source": "dev_community",
  "created_at": "2025-12-09T10:00:00Z",
  "updated_at": "2025-12-10T15:00:00Z",
  "expires_at": "2025-12-15T00:00:00Z"
}
```

---

#### `GET /v1/opportunities/matching/{developer_id}`
**Purpose**: Get opportunities perfectly matched to a specific developer's profile.

**Query Parameters**:
```
type=hackathon,job (optional)
limit=25 (optional, default: 25)
offset=0 (optional)
min_match_score=70 (optional, default: 50)
```

**Response** (200):
```json
{
  "success": true,
  "developer_id": "uuid-12345",
  "developer_name": "Alex Chen",
  "total_matches": 12,
  "matches": [
    {
      "id": "opp-uuid-001",
      "title": "AI Hackathon 2025",
      "type": "hackathon",
      "match_score": 95,
      "match_reasons": [
        "Matches 4/4 required skills (TypeScript, Python, AI/ML, Node.js)",
        "Experience level exceeds requirement (Advanced > Intermediate)",
        "Aligns with 3/3 interests (AI, Backend, SaaS)"
      ],
      "deadline": "2025-12-14T23:59:59Z",
      "prize_pool": 5000,
      "application_url": "https://example.com/apply"
    }
  ]
}
```

---

### 3.3 Bulk & Analytics Endpoints

#### `POST /v1/opportunities/bulk-ingest`
**Purpose**: Bulk ingest opportunities (for internal use or data updates).

**Request Body**:
```json
{
  "source": "dev_community",
  "opportunities": [
    {
      "title": "Hackathon Name",
      "type": "hackathon",
      "description": "...",
      "required_skills": ["TypeScript"],
      "experience_level_required": "beginner",
      "category": ["AI"],
      "location": "Remote",
      "deadline": "2025-12-14T23:59:59Z",
      "prize_pool": 5000,
      "application_url": "https://..."
    }
  ]
}
```

**Response** (200):
```json
{
  "success": true,
  "ingested_count": 15,
  "failed_count": 0,
  "message": "Successfully ingested 15 opportunities"
}
```

---

#### `GET /v1/analytics/top-opportunities`
**Purpose**: Get trending opportunities by views and applications.

**Query Parameters**:
```
period=week (day, week, month)
type=hackathon (optional)
limit=10
```

**Response** (200):
```json
{
  "success": true,
  "period": "week",
  "opportunities": [
    {
      "id": "opp-uuid-001",
      "title": "AI Hackathon 2025",
      "views": 324,
      "applications": 48,
      "engagement_score": 87
    }
  ]
}
```

---

#### `POST /v1/matches/track`
**Purpose**: Track when a developer views or applies to an opportunity (for analytics).

**Request Body**:
```json
{
  "developer_id": "uuid-12345",
  "opportunity_id": "opp-uuid-001",
  "action": "viewed"
}
```

**Response** (200):
```json
{
  "success": true,
  "message": "Action tracked successfully"
}
```

---

### 3.4 Authentication & API Key Endpoints

#### `POST /v1/auth/generate-key`
**Purpose**: Generate a new API key for a developer.

**Request Body**:
```json
{
  "name": "My Hackathon App",
  "rate_limit": 1000
}
```

**Response** (201):
```json
{
  "success": true,
  "api_key": "sk_dev_abc123xyz789...",
  "name": "My Hackathon App",
  "rate_limit": 1000,
  "message": "Save your API key securely. You won't see it again."
}
```

---

#### `GET /v1/auth/keys`
**Purpose**: List all API keys for authenticated developer.

**Response** (200):
```json
{
  "success": true,
  "keys": [
    {
      "id": "key-uuid-001",
      "name": "My Hackathon App",
      "rate_limit": 1000,
      "last_used_at": "2025-12-10T14:30:00Z",
      "created_at": "2025-12-09T10:00:00Z"
    }
  ]
}
```

---

#### `DELETE /v1/auth/keys/{key_id}`
**Purpose**: Revoke an API key.

**Response** (200):
```json
{
  "success": true,
  "message": "API key revoked successfully"
}
```

---

## 4. SMART MATCHING ALGORITHM

### Matching Logic (Pseudo-code)

```
function calculateMatchScore(developer, opportunity):
  score = 0
  reasons = []
  
  // Skill matching (40% weight)
  matchedSkills = count(intersection(developer.skills, opportunity.required_skills))
  totalRequiredSkills = count(opportunity.required_skills)
  skillScore = (matchedSkills / totalRequiredSkills) * 100
  score += skillScore * 0.4
  reasons.push(`Matches ${matchedSkills}/${totalRequiredSkills} required skills`)
  
  // Experience level matching (30% weight)
  if developer.experience_level >= opportunity.experience_level_required:
    experienceScore = 100
    reasons.push(`Experience level matches/exceeds requirement`)
  else:
    experienceScore = 50
    reasons.push(`Experience level below requirement`)
  score += experienceScore * 0.3
  
  // Interest alignment (20% weight)
  matchedInterests = count(intersection(developer.interests, opportunity.category))
  totalOpportunityCategories = count(opportunity.category)
  interestScore = (matchedInterests / totalOpportunityCategories) * 100
  score += interestScore * 0.2
  reasons.push(`Aligns with ${matchedInterests}/${totalOpportunityCategories} interests`)
  
  // Location preference (10% weight)
  if opportunity.remote_eligible OR developer.willing_to_relocate OR same_location:
    locationScore = 100
  else:
    locationScore = 50
  score += locationScore * 0.1
  
  // Deadline proximity bonus (5% bonus if < 3 days)
  if daysUntilDeadline(opportunity.deadline) < 3:
    score += 5
    reasons.push("Deadline approaching - apply soon!")
  
  return { score: min(score, 100), reasons }
```

---

## 5. DATA SOURCES FOR INITIAL SEEDING

### Sources to Integrate:

1. **DEV Community API** (`https://dev.to/api/`)
   - Scrape hackathon announcements and challenge posts
   
2. **GitHub Jobs API** (Legacy or alternative)
   - Filter for remote/backend positions
   
3. **Twitter/X API** (Optional, with mentions of `#hackathon`, `#buildinpublic`)
   - Track hackathon announcements
   
4. **ProductHunt API**
   - Upcoming launches and competitions
   
5. **Public Hackathon Platforms**
   - Devpost API (if available)
   - Indiehackers API
   
6. **Manual Seeding**
   - Pre-populate with 20-30 high-quality opportunities for demo

---

## 6. ERROR HANDLING & RESPONSES

### Standard Error Response Format

```json
{
  "success": false,
  "error": {
    "code": "INVALID_DEVELOPER_ID",
    "message": "The provided developer_id does not exist",
    "details": {
      "developer_id": "uuid-invalid"
    }
  }
}
```

### HTTP Status Codes
- **200**: Success
- **201**: Created
- **400**: Bad Request (invalid parameters)
- **401**: Unauthorized (missing/invalid API key)
- **403**: Forbidden (rate limit exceeded)
- **404**: Not Found (resource doesn't exist)
- **500**: Server Error

---

## 7. RATE LIMITING

- **Public API Key**: 100 requests/hour
- **Registered Developer Key**: 1,000 requests/hour
- **Premium Key** (for submission): 5,000 requests/hour

Rate limit headers in response:
```
X-RateLimit-Limit: 1000
X-RateLimit-Remaining: 987
X-RateLimit-Reset: 1702250400
```

---

## 8. DOCUMENTATION & DEPLOYMENT

### OpenAPI/Swagger Spec
Generate comprehensive OpenAPI 3.1 spec covering all endpoints, request/response schemas, authentication.

### Deployment Checklist
- [ ] All endpoints tested with curl/Postman
- [ ] Rate limiting working
- [ ] API keys generating and validating
- [ ] Error handling for all edge cases
- [ ] OpenAPI spec auto-generated and accessible
- [ ] CORS headers configured
- [ ] Database backup strategy
- [ ] Monitoring/logging in place

### Public Submission Assets
1. **Live API URL**: `https://your-xano-workspace.xano.io/api/v1`
2. **OpenAPI Docs**: Accessible at `/api/docs`
3. **README.md**: Quick-start guide with example curl commands
4. **Postman Collection**: Pre-built requests for all endpoints

---

## 9. BUILD TIMELINE (4 Days)

### Day 1 (Dec 10-11, Evening + Night)
- [ ] Create Xano workspace and database schema
- [ ] Set up tables: developers, opportunities, matches, api_keys
- [ ] Create initial 20 test opportunities (manual seed)
- [ ] Use Claude Code to generate POST /developers/register endpoint
- [ ] Use Claude Code to generate GET /developers/{id} endpoint

### Day 2 (Dec 11-12)
- [ ] Build search endpoint with filtering logic
- [ ] Implement matching algorithm
- [ ] Add API key authentication middleware
- [ ] Build GET /opportunities/matching/{developer_id}
- [ ] Integrate 2-3 data sources (DEV Community, GitHub Jobs)
- [ ] Test all endpoints with sample data

### Day 3 (Dec 12-13)
- [ ] Add rate limiting
- [ ] Build analytics endpoints
- [ ] Write comprehensive OpenAPI spec
- [ ] Create Postman collection
- [ ] Test edge cases and error scenarios
- [ ] Deploy to production Xano workspace

### Day 4 (Dec 13-14)
- [ ] Final testing and bug fixes
- [ ] Write submission README with screenshots
- [ ] Create dev.to blog post highlighting the API
- [ ] Submit before 11:59 PM PST
- [ ] Share API with friends for beta feedback (social proof)

---

## 10. SUBMISSION NARRATIVE

### Key Points to Highlight
1. **Built in 3 days using AI**: "Generated 60% of endpoint logic via Claude Code, then hardened for production"
2. **Real problem solved**: "Saves developers hours searching for opportunities"
3. **Intelligent matching**: "AI-powered relevance scoring using skill/interest/experience algorithms"
4. **Production-ready**: "Full authentication, rate limiting, error handling, OpenAPI documentation"
5. **Extensible**: "Data sources can be added; schema supports future opportunity types"

### Example Submission Post Hook
> *"I built a Developer Opportunity Aggregator API that finds the perfect hackathon, job, or grant for any developer—powered by intelligent matching and AI-generated backend logic. In 3 days using Xano and Claude Code, I shipped a production-ready public API with full authentication and rate limiting. Here's how I did it..."*

---

## 11. SUCCESS METRICS FOR JUDGING

✅ **Functionality**: All endpoints work; data is accurate  
✅ **API Design**: RESTful, intuitive, well-documented  
✅ **AI Integration**: Clear demonstration of AI-to-production workflow  
✅ **Production Readiness**: Authentication, rate limiting, error handling  
✅ **Speed**: Built in 3 days (shows Xano + AI efficiency)  
✅ **Scalability**: Schema supports growth; code is maintainable  

---

**Ready for Claude Code? Start with the database schema in Xano, then build endpoints in order: Auth → Register Developer → Search Opportunities → Matching Algorithm → Analytics.**

**You've got this. 4 days, $3,000 prize, US-focused opportunities. Let's go.**
