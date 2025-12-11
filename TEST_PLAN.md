# Developer Opportunity Aggregator API - Comprehensive Test Plan

**Project**: Luna API (Developer Opportunity Aggregator)  
**Date**: December 2025  
**Status**: Pre-Production Testing

---

## Table of Contents

1. [Test Overview](#test-overview)
2. [Prerequisites](#prerequisites)
3. [Database Schema Tests](#database-schema-tests)
4. [Authentication & API Key Tests](#authentication--api-key-tests)
5. [Developer Profile Endpoints Tests](#developer-profile-endpoints-tests)
6. [Opportunity Search & Matching Tests](#opportunity-search--matching-tests)
7. [Matching Algorithm Tests](#matching-algorithm-tests)
8. [Analytics & Tracking Tests](#analytics--tracking-tests)
9. [Bulk Operations Tests](#bulk-operations-tests)
10. [Error Handling & Edge Cases](#error-handling--edge-cases)
11. [Integration Tests](#integration-tests)
12. [Performance Tests](#performance-tests)
13. [Test Execution Checklist](#test-execution-checklist)

---

## Test Overview

### Purpose

This test plan validates the complete Developer Opportunity Aggregator API implementation, ensuring all endpoints, matching algorithms, and data operations function correctly before production deployment.

### Scope

- **Tables**: developers, opportunities, matches, api_keys
- **API Endpoints**: 15+ endpoints across 6 API groups
- **Functions**: Matching algorithm, seed data function
- **Features**: Search, filtering, matching, analytics, authentication

### Test Environment Requirements

- Xano workspace with all tables created
- API endpoints deployed and accessible
- Test API keys generated
- Sample data seeded (via seed function)

---

## Prerequisites

### 1. Setup Test Environment

```bash
# 1. Push all changes to Xano
# 2. Verify all tables exist:
#    - developers
#    - opportunities
#    - matches
#    - api_keys

# 3. Seed sample opportunities
# Call: POST /api:v1/admin_seed (or function.run "data/seed_opportunities")

# 4. Generate test API keys
# Call: POST /api:v1/auth_generate_key
```

### Base URL Format

**Important**: Xano uses a colon (`:`) to separate the API group, not a slash (`/`).

- **Correct**: `https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/endpoint_name`
- **Incorrect**: `https://xmsx-hkkx-nz6p.n7e.xano.io/api/v1/endpoint_name`

### 2. Test Data Preparation

**Test Developer Profiles:**

- Developer 1: Advanced, TypeScript/React, AI interests, San Francisco
- Developer 2: Beginner, JavaScript/HTML, Web Development interests, Remote
- Developer 3: Expert, Python/AI/ML, AI/ML interests, willing to relocate
- Developer 4: Intermediate, Full Stack, multiple interests

**Test Opportunities:**

- Various types: hackathons, jobs, grants, scholarships, learning resources, competitions
- Different experience levels: beginner, intermediate, advanced, expert, any
- Mix of remote and location-based
- Various deadlines (some expired, some upcoming)

---

## Database Schema Tests

### Test 1.1: Developers Table Structure

**Objective**: Verify developers table schema is correct

**Test Steps**:

1. Verify all required fields exist:

   - `id` (UUID, primary key)
   - `email` (unique, indexed)
   - `name`, `skills[]`, `experience_level`, `interests[]`
   - `location`, `willing_to_relocate`, `looking_for[]`
   - `created_at`, `updated_at`

2. Verify indexes:
   - Primary key on `id`
   - Unique index on `email`
   - GIN indexes on `skills[]` and `interests[]`
   - B-tree index on `experience_level`

**Expected Result**: All fields and indexes exist correctly

---

### Test 1.2: Opportunities Table Structure

**Objective**: Verify opportunities table schema is correct

**Test Steps**:

1. Verify all required fields exist:

   - `id` (UUID, primary key)
   - `title`, `type` (enum), `description`
   - `required_skills[]`, `experience_level_required` (enum)
   - `category[]`, `location`, `remote_eligible`
   - `deadline`, `prize_pool`, `application_url`
   - `source` (enum), `view_count`, `application_count`
   - `created_at`, `updated_at`, `expires_at`

2. Verify enum values:
   - `type`: hackathon, job, grant, scholarship, learning_resource, competition
   - `experience_level_required`: beginner, intermediate, advanced, expert, any
   - `source`: dev_community, twitter_hackathons, github_jobs, producthunt, external_api, manual

**Expected Result**: All fields and enums are correct

---

### Test 1.3: Matches Table Structure

**Objective**: Verify matches table structure and relationships

**Test Steps**:

1. Verify foreign key relationships:

   - `developer_id` → `developers.id`
   - `opportunity_id` → `opportunities.id`

2. Verify unique constraint on `(developer_id, opportunity_id)`

3. Verify fields:
   - `match_score` (0-100)
   - `reason_matched[]`
   - `viewed_at`, `applied_at`, `created_at`

**Expected Result**: Relationships and constraints are correct

---

### Test 1.4: API Keys Table Structure

**Objective**: Verify api_keys table structure

**Test Steps**:

1. Verify fields:

   - `id`, `key_hash` (unique, sensitive)
   - `developer_id` (nullable, foreign key)
   - `name`, `rate_limit`, `last_used_at`
   - `created_at`, `revoked_at`

2. Verify unique index on `key_hash`

**Expected Result**: Schema is correct

---

## Authentication & API Key Tests

### Test 2.1: Generate API Key

**Endpoint**: `POST /api:v1/auth_generate_key`

**Test Cases**:

#### TC 2.1.1: Generate Public API Key

**Request**:

```json
{
  "name": "Test Public Key",
  "rate_limit": 100
}
```

**Expected Response** (201):

```json
{
  "success": true,
  "api_key": "sk_dev_...",
  "id": "uuid",
  "name": "Test Public Key",
  "rate_limit": 100,
  "message": "Save your API key securely..."
}
```

**Validations**:

- ✅ API key starts with `sk_dev_`
- ✅ Key is unique
- ✅ `developer_id` is null (public key)
- ✅ Key hash is stored (not plain text)

---

#### TC 2.1.2: Generate API Key with Developer ID

**Request**:

```json
{
  "name": "Developer Key",
  "rate_limit": 1000,
  "developer_id": "<valid-developer-id>"
}
```

**Expected Response**:

- ✅ API key generated
- ✅ `developer_id` is set correctly
- ✅ Developer exists validation works

---

#### TC 2.1.3: Generate Key with Invalid Developer ID

**Request**:

```json
{
  "name": "Test Key",
  "developer_id": "invalid-uuid"
}
```

**Expected Response** (400):

- ✅ Error: "Developer not found with the provided ID"

---

#### TC 2.1.4: Generate Key with Invalid Rate Limit

**Request**:

```json
{
  "name": "Test Key",
  "rate_limit": 6000 // exceeds max
}
```

**Expected Response** (400):

- ✅ Validation error for rate limit

---

### Test 2.2: List API Keys

**Endpoint**: `GET /api:v1/auth_keys?developer_id=<id>`

**Test Cases**:

#### TC 2.2.1: List Keys for Developer

**Request**: `GET /api:v1/auth_keys?developer_id=<valid-id>`

**Expected Response** (200):

```json
{
  "success": true,
  "developer_id": "uuid",
  "keys": [
    {
      "id": "uuid",
      "name": "Test Key",
      "rate_limit": 100,
      "last_used_at": null,
      "created_at": "timestamp"
    }
  ]
}
```

**Validations**:

- ✅ Only non-revoked keys returned
- ✅ `key_hash` is NOT exposed
- ✅ Keys sorted by `created_at` desc

---

#### TC 2.2.2: List Keys for Non-existent Developer

**Request**: `GET /api:v1/auth_keys?developer_id=<invalid-id>`

**Expected Response** (404):

- ✅ Error: "Developer not found"

---

### Test 2.3: Revoke API Key

**Endpoint**: `DELETE /api:v1/auth_revoke_key?key_id=<id>`

**Test Cases**:

#### TC 2.3.1: Revoke Valid Key

**Request**: `DELETE /api:v1/auth_revoke_key?key_id=<valid-key-id>`

**Expected Response** (200):

```json
{
  "success": true,
  "message": "API key revoked successfully",
  "key_id": "uuid"
}
```

**Validations**:

- ✅ `revoked_at` timestamp is set
- ✅ Key cannot be used after revocation

---

#### TC 2.3.2: Revoke Already Revoked Key

**Request**: `DELETE /api:v1/auth_revoke_key?key_id=<revoked-key-id>`

**Expected Response** (400):

- ✅ Error: "API key is already revoked"

---

#### TC 2.3.3: Revoke Non-existent Key

**Request**: `DELETE /api:v1/auth_revoke_key?key_id=<invalid-id>`

**Expected Response** (404):

- ✅ Error: "API key not found"

---

## Developer Profile Endpoints Tests

### Test 3.1: Register Developer

**Endpoint**: `POST /api:v1/developers_register`

**Test Cases**:

#### TC 3.1.1: Register Valid Developer

**Request**:

```json
{
  "email": "test@example.com",
  "name": "Test Developer",
  "skills": ["TypeScript", "React", "Node.js"],
  "experience_level": "advanced",
  "interests": ["AI", "Backend", "SaaS"],
  "location": "San Francisco, CA",
  "willing_to_relocate": false,
  "looking_for": ["hackathons", "jobs"]
}
```

**Expected Response** (201):

```json
{
  "success": true,
  "developer_id": "uuid",
  "message": "Profile created successfully"
}
```

**Validations**:

- ✅ Developer created with correct data
- ✅ `created_at` and `updated_at` are set
- ✅ Email is lowercased and trimmed

---

#### TC 3.1.2: Register with Duplicate Email

**Request**: Same email as TC 3.1.1

**Expected Response** (400):

- ✅ Error: "A developer with this email already exists"

---

#### TC 3.1.3: Register with Empty Skills

**Request**:

```json
{
  "email": "test2@example.com",
  "name": "Test",
  "skills": [],
  "experience_level": "beginner",
  "interests": ["Web"]
}
```

**Expected Response** (400):

- ✅ Error: "At least one skill is required"

---

#### TC 3.1.4: Register with Empty Interests

**Request**:

```json
{
  "email": "test3@example.com",
  "name": "Test",
  "skills": ["JavaScript"],
  "experience_level": "beginner",
  "interests": []
}
```

**Expected Response** (400):

- ✅ Error: "At least one interest is required"

---

#### TC 3.1.5: Register with Optional Fields

**Request**:

```json
{
  "email": "test4@example.com",
  "name": "Remote Developer",
  "skills": ["Python"],
  "experience_level": "intermediate",
  "interests": ["AI"],
  "location": null,
  "willing_to_relocate": true
}
```

**Expected Response** (201):

- ✅ Developer created successfully
- ✅ Optional fields handled correctly

---

### Test 3.2: Get Developer

**Endpoint**: `GET /api:v1/developers_get?developer_id={developer_id}`

**Test Cases**:

#### TC 3.2.1: Get Valid Developer

**Request**: `GET /api:v1/developers_get?developer_id=<valid-id>`

**Expected Response** (200):

```json
{
  "id": "uuid",
  "email": "test@example.com",
  "name": "Test Developer",
  "skills": ["TypeScript", "React"],
  "experience_level": "advanced",
  "interests": ["AI", "Backend"],
  "location": "San Francisco, CA",
  "willing_to_relocate": false,
  "looking_for": ["hackathons", "jobs"],
  "created_at": "timestamp",
  "updated_at": "timestamp"
}
```

**Validations**:

- ✅ All fields returned correctly
- ✅ Email is returned (sensitive field)

---

#### TC 3.2.2: Get Non-existent Developer

**Request**: `GET /api:v1/developers_get?developer_id=<invalid-id>`

**Expected Response** (404):

- ✅ Error: "Developer not found"

---

### Test 3.3: Update Developer

**Endpoint**: `PUT /api:v1/developers_update`

**Test Cases**:

#### TC 3.3.1: Update Single Field (Name)

**Request**:

```json
{
  "name": "Updated Name"
}
```

**Expected Response** (200):

```json
{
  "success": true,
  "message": "Profile updated successfully",
  "updated_fields": ["name"]
}
```

**Validations**:

- ✅ Only `name` is updated
- ✅ `updated_at` timestamp changes
- ✅ Other fields remain unchanged

---

#### TC 3.3.2: Update Multiple Fields

**Request**:

```json
{
  "skills": ["TypeScript", "React", "Vue"],
  "interests": ["AI", "Frontend"],
  "location": "New York, NY"
}
```

**Expected Response** (200):

- ✅ All specified fields updated
- ✅ `updated_fields` contains all changed fields

---

#### TC 3.3.3: Update with Empty Skills Array

**Request**:

```json
{
  "skills": []
}
```

**Expected Response** (400):

- ✅ Error: "At least one skill is required"

---

#### TC 3.3.4: Update Non-existent Developer

**Request**: `PUT /api:v1/developers_update` with `developer_id=<invalid-id>`

**Expected Response** (404):

- ✅ Error: "Developer not found"

---

## Opportunity Search & Matching Tests

### Test 4.1: Search Opportunities

**Endpoint**: `GET /api:v1/opportunities_search`

**Test Cases**:

#### TC 4.1.1: Basic Search (No Filters)

**Request**: `GET /api:v1/opportunities_search`

**Expected Response** (200):

```json
{
  "success": true,
  "total_count": 28,
  "returned_count": 20,
  "offset": 0,
  "opportunities": [...]
}
```

**Validations**:

- ✅ Returns all active opportunities (not expired)
- ✅ Default limit is 20
- ✅ Default sort is relevance
- ✅ Pagination works

---

#### TC 4.1.2: Filter by Type

**Request**: `GET /api:v1/opportunities_search?type=hackathon,job`

**Expected Response** (200):

- ✅ Only hackathons and jobs returned
- ✅ Other types excluded

---

#### TC 4.1.3: Filter by Skills

**Request**: `GET /api:v1/opportunities_search?skills=TypeScript,React`

**Expected Response** (200):

- ✅ Only opportunities requiring TypeScript or React
- ✅ Partial skill matches work

---

#### TC 4.1.4: Filter by Experience Level

**Request**: `GET /api:v1/opportunities_search?experience_level=advanced`

**Expected Response** (200):

- ✅ Only opportunities requiring "advanced" or "any"
- ✅ Lower experience levels excluded

---

#### TC 4.1.5: Filter by Location

**Request**: `GET /api:v1/opportunities_search?location=Remote`

**Expected Response** (200):

- ✅ Remote opportunities returned
- ✅ Location matching is case-insensitive
- ✅ Partial location matches work (e.g., "San Francisco" matches "San Francisco, CA")

---

#### TC 4.1.6: Filter by Remote Only

**Request**: `GET /api:v1/opportunities_search?remote_only=true`

**Expected Response** (200):

- ✅ Only `remote_eligible: true` opportunities returned

---

#### TC 4.1.7: Filter by Deadline Range

**Request**: `GET /api:v1/opportunities_search?deadline_after=2025-12-10&deadline_before=2025-12-31`

**Expected Response** (200):

- ✅ Only opportunities with deadlines in range
- ✅ Date parsing works correctly

---

#### TC 4.1.8: Search with Developer ID (Smart Matching)

**Request**: `GET /api:v1/opportunities_search?developer_id=<valid-id>`

**Expected Response** (200):

- ✅ Each opportunity includes `match_score` (0-100)
- ✅ Each opportunity includes `match_reasons[]`
- ✅ Opportunities sorted by relevance (match_score desc)

**Validations**:

- ✅ Match scores are calculated correctly
- ✅ Match reasons are descriptive
- ✅ Scores are between 0-100

---

#### TC 4.1.9: Sort by Deadline

**Request**: `GET /api:v1/opportunities_search?sort_by=deadline`

**Expected Response** (200):

- ✅ Opportunities sorted by deadline (ascending)
- ✅ Null deadlines handled correctly

---

#### TC 4.1.10: Sort by Created At

**Request**: `GET /api:v1/opportunities_search?sort_by=created_at`

**Expected Response** (200):

- ✅ Opportunities sorted by created_at (descending)

---

#### TC 4.1.11: Pagination

**Request**: `GET /api:v1/opportunities_search?limit=10&offset=10`

**Expected Response** (200):

- ✅ Returns 10 opportunities
- ✅ `offset` works correctly
- ✅ `total_count` reflects all matching opportunities

---

#### TC 4.1.12: Multiple Filters Combined

**Request**: `GET /api:v1/opportunities_search?type=hackathon&skills=Python&experience_level=intermediate&remote_only=true`

**Expected Response** (200):

- ✅ All filters applied correctly
- ✅ Results match all criteria

---

### Test 4.2: Get Opportunity

**Endpoint**: `GET /api:v1/opportunities_get?opportunity_id={opportunity_id}`

**Test Cases**:

#### TC 4.2.1: Get Valid Opportunity

**Request**: `GET /api:v1/opportunities_get?opportunity_id=<valid-id>`

**Expected Response** (200):

```json
{
  "id": "uuid",
  "title": "AI Hackathon 2025",
  "type": "hackathon",
  "description": "...",
  "required_skills": ["Python", "AI/ML"],
  "experience_level_required": "intermediate",
  "category": ["AI", "Backend"],
  "location": "Remote",
  "remote_eligible": true,
  "deadline": "timestamp",
  "prize_pool": 10000,
  "application_url": "https://...",
  "source": "manual",
  "view_count": 0,
  "created_at": "timestamp",
  "updated_at": "timestamp",
  "expires_at": "timestamp"
}
```

**Validations**:

- ✅ All fields returned
- ✅ `view_count` increments if `increment_views=true` (default)

---

#### TC 4.2.2: Get Opportunity Without Incrementing Views

**Request**: `GET /api:v1/opportunities_get?opportunity_id=<id>&increment_views=false`

**Expected Response** (200):

- ✅ `view_count` does NOT increment

---

#### TC 4.2.3: Get Non-existent Opportunity

**Request**: `GET /api:v1/opportunities_get?opportunity_id=<invalid-id>`

**Expected Response** (404):

- ✅ Error: "Opportunity not found"

---

### Test 4.3: Get Matching Opportunities

**Endpoint**: `GET /api:v1/opportunities_matching?developer_id=<id>`

**Test Cases**:

#### TC 4.3.1: Get Matches for Valid Developer

**Request**: `GET /api:v1/opportunities_matching?developer_id=<valid-id>`

**Expected Response** (200):

```json
{
  "success": true,
  "developer_id": "uuid",
  "developer_name": "Test Developer",
  "total_matches": 12,
  "returned_count": 12,
  "offset": 0,
  "min_match_score": 50,
  "matches": [
    {
      "id": "uuid",
      "title": "...",
      "type": "hackathon",
      "match_score": 95,
      "match_reasons": [...],
      "deadline": "timestamp",
      "prize_pool": 10000,
      "application_url": "https://..."
    }
  ]
}
```

**Validations**:

- ✅ Only opportunities with `match_score >= min_match_score` (default 50)
- ✅ Sorted by `match_score` descending
- ✅ Filtered by developer's `looking_for` preferences
- ✅ All matches have scores and reasons

---

#### TC 4.3.2: Filter by Type

**Request**: `GET /api:v1/opportunities_matching?developer_id=<id>&type=hackathon`

**Expected Response** (200):

- ✅ Only hackathons returned
- ✅ Still filtered by `looking_for` preferences

---

#### TC 4.3.3: Custom Minimum Match Score

**Request**: `GET /api:v1/opportunities_matching?developer_id=<id>&min_match_score=70`

**Expected Response** (200):

- ✅ Only opportunities with score >= 70 returned

---

#### TC 4.3.4: Pagination

**Request**: `GET /api:v1/opportunities_matching?developer_id=<id>&limit=10&offset=0`

**Expected Response** (200):

- ✅ Pagination works correctly

---

#### TC 4.3.5: Non-existent Developer

**Request**: `GET /api:v1/opportunities_matching?developer_id=<invalid-id>`

**Expected Response** (404):

- ✅ Error: "Developer not found"

---

## Matching Algorithm Tests

### Test 5.1: Match Score Calculation

**Function**: `matching/calculate_match_score`

**Test Cases**:

#### TC 5.1.1: Perfect Match

**Input**:

- Developer: skills=["TypeScript", "React"], experience="advanced", interests=["AI", "Backend"]
- Opportunity: required_skills=["TypeScript", "React"], experience_required="advanced", category=["AI", "Backend"], remote_eligible=true

**Expected Result**:

- ✅ Score: ~100 (40% skills + 30% experience + 20% interests + 10% location)
- ✅ Reasons include all match components

---

#### TC 5.1.2: Partial Skill Match

**Input**:

- Developer: skills=["TypeScript", "React", "Node.js"]
- Opportunity: required_skills=["TypeScript", "React", "Python", "Docker"]

**Expected Result**:

- ✅ Score: Skills component = (2/4) _ 100 _ 0.4 = 20 points
- ✅ Reason: "Matches 2/4 required skills (TypeScript, React)"

---

#### TC 5.1.3: Experience Level Matching

**Test Cases**:

- Developer: "expert", Opportunity: "advanced" → Full points (30%)
- Developer: "intermediate", Opportunity: "advanced" → Partial points (15%)
- Developer: "advanced", Opportunity: "any" → Full points (30%)

**Expected Results**:

- ✅ Higher experience meets lower requirements
- ✅ "any" accepts all levels
- ✅ Lower experience gets partial credit

---

#### TC 5.1.4: Interest Alignment

**Input**:

- Developer: interests=["AI", "Backend", "SaaS"]
- Opportunity: category=["AI", "Backend"]

**Expected Result**:

- ✅ Interest score = (2/2) _ 100 _ 0.2 = 20 points
- ✅ Reason: "Aligns with 2/2 interests (AI, Backend)"

---

#### TC 5.1.5: Location Matching

**Test Cases**:

- Remote eligible → Full points (10%)
- Developer willing to relocate → Full points (10%)
- Same location (case-insensitive) → Full points (10%)
- Different locations → Partial points (5%)
- No location info → Partial points (7.5%)

**Expected Results**:

- ✅ Remote opportunities always get full location points
- ✅ Location matching is case-insensitive and partial
- ✅ "San Francisco" matches "San Francisco, CA"

---

#### TC 5.1.6: Deadline Proximity Bonus

**Input**:

- Deadline: 2 days from now

**Expected Result**:

- ✅ +5 bonus points added
- ✅ Reason: "Deadline approaching - apply soon! (2.0 days left)"

---

#### TC 5.1.7: Score Capping

**Input**: Perfect match + deadline bonus

**Expected Result**:

- ✅ Final score capped at 100 (not 105)

---

#### TC 5.1.8: No Skills Required

**Input**:

- Opportunity: required_skills=[]

**Expected Result**:

- ✅ Skills component = 100 \* 0.4 = 40 points
- ✅ Reason: "No specific skills required"

---

#### TC 5.1.9: No Categories Defined

**Input**:

- Opportunity: category=[]

**Expected Result**:

- ✅ Interest component = 100 \* 0.2 = 20 points
- ✅ Reason: "No specific categories defined"

---

## Analytics & Tracking Tests

### Test 6.1: Track Match Action

**Endpoint**: `POST /api:v1/matches_track`

**Test Cases**:

#### TC 6.1.1: Track View Action (New Match)

**Request**:

```json
{
  "developer_id": "<valid-id>",
  "opportunity_id": "<valid-id>",
  "action": "viewed"
}
```

**Expected Response** (200):

```json
{
  "success": true,
  "message": "Action tracked successfully",
  "action": "viewed",
  "developer_id": "uuid",
  "opportunity_id": "uuid"
}
```

**Validations**:

- ✅ New match record created
- ✅ `match_score` calculated and stored
- ✅ `reason_matched[]` stored
- ✅ `viewed_at` timestamp set
- ✅ `created_at` timestamp set

---

#### TC 6.1.2: Track View Action (Existing Match)

**Request**: Same developer + opportunity as TC 6.1.1

**Expected Response** (200):

- ✅ Existing match record updated
- ✅ `viewed_at` timestamp updated
- ✅ `match_score` and `reason_matched` remain unchanged

---

#### TC 6.1.3: Track Apply Action (New Match)

**Request**:

```json
{
  "developer_id": "<valid-id>",
  "opportunity_id": "<valid-id>",
  "action": "applied"
}
```

**Expected Response** (200):

- ✅ Match record created with `applied_at` set
- ✅ Opportunity's `application_count` incremented

---

#### TC 6.1.4: Track Apply Action (Existing Match)

**Request**: Same as TC 6.1.3

**Expected Response** (200):

- ✅ `applied_at` timestamp updated
- ✅ `application_count` incremented again

---

#### TC 6.1.5: Track with Invalid Developer

**Request**:

```json
{
  "developer_id": "<invalid-id>",
  "opportunity_id": "<valid-id>",
  "action": "viewed"
}
```

**Expected Response** (404):

- ✅ Error: "Developer not found"

---

#### TC 6.1.6: Track with Invalid Opportunity

**Request**:

```json
{
  "developer_id": "<valid-id>",
  "opportunity_id": "<invalid-id>",
  "action": "viewed"
}
```

**Expected Response** (404):

- ✅ Error: "Opportunity not found"

---

### Test 6.2: Top Opportunities Analytics

**Endpoint**: `GET /api:v1/analytics_top_opportunities`

**Test Cases**:

#### TC 6.2.1: Get Top Opportunities (Default: Week)

**Request**: `GET /api:v1/analytics_top_opportunities`

**Expected Response** (200):

```json
{
  "success": true,
  "period": "week",
  "type_filter": null,
  "opportunities": [
    {
      "id": "uuid",
      "title": "...",
      "type": "hackathon",
      "description": "...",
      "deadline": "timestamp",
      "prize_pool": 10000,
      "remote_eligible": true,
      "application_url": "https://...",
      "views": 150,
      "applications": 25,
      "engagement_score": 400,
      "match_count": 45
    }
  ]
}
```

**Validations**:

- ✅ Sorted by `engagement_score` descending
- ✅ `engagement_score = (views * 1) + (applications * 10)`
- ✅ `match_count` from matches table
- ✅ Default limit is 10

---

#### TC 6.2.2: Filter by Period (Day)

**Request**: `GET /api:v1/analytics_top_opportunities?period=day`

**Expected Response** (200):

- ✅ Period calculation works (24 hours)

---

#### TC 6.2.3: Filter by Period (Month)

**Request**: `GET /api:v1/analytics_top_opportunities?period=month`

**Expected Response** (200):

- ✅ Period calculation works (30 days)

---

#### TC 6.2.4: Filter by Type

**Request**: `GET /api:v1/analytics_top_opportunities?type=hackathon`

**Expected Response** (200):

- ✅ Only hackathons returned

---

#### TC 6.2.5: Custom Limit

**Request**: `GET /api:v1/analytics_top_opportunities?limit=20`

**Expected Response** (200):

- ✅ Returns top 20 opportunities

---

## Admin & Seed Tests

### Test 7.1: Seed Sample Opportunities

**Endpoint**: `POST /api:v1/admin_seed`

**Test Cases**:

#### TC 7.1.1: Seed Opportunities (Without Clearing)

**Request**:

```json
{
  "clear_existing": false
}
```

**Expected Response** (200):

```json
{
  "success": true,
  "seeded_count": 28,
  "message": "Successfully seeded 28 sample opportunities"
}
```

**Validations**:

- ✅ 28 opportunities created (6 hackathons, 6 jobs, 4 grants, 4 scholarships, 4 learning resources, 4 competitions)
- ✅ All opportunity types represented
- ✅ Existing opportunities remain (if any)

---

#### TC 7.1.2: Seed Opportunities (Clear Existing)

**Request**:

```json
{
  "clear_existing": true
}
```

**Expected Response** (200):

- ✅ All existing opportunities deleted
- ✅ 28 new opportunities created
- ✅ `seeded_count = 28`

---

#### TC 7.1.3: Verify Seeded Data

**Request**: `GET /api:v1/opportunities_search`

**Expected Response** (200):

- ✅ All 28 opportunities searchable
- ✅ All types, skills, categories populated correctly
- ✅ Deadlines set correctly (relative to "now")

---

## Bulk Operations Tests

### Test 8.1: Bulk Ingest Opportunities

**Endpoint**: `POST /api:v1/opportunities_bulk_ingest`

**Test Cases**:

#### TC 7.1.1: Ingest Valid Opportunities

**Request**:

```json
{
  "source": "manual",
  "opportunities": [
    {
      "title": "Test Hackathon",
      "type": "hackathon",
      "description": "Test description",
      "required_skills": ["Python"],
      "experience_level_required": "intermediate",
      "category": ["AI"],
      "location": "Remote",
      "remote_eligible": true,
      "deadline": "2025-12-31T23:59:59Z",
      "prize_pool": 5000,
      "application_url": "https://example.com"
    }
  ]
}
```

**Expected Response** (200):

```json
{
  "success": true,
  "source": "manual",
  "ingested_count": 1,
  "failed_count": 0,
  "errors": [],
  "message": "Successfully ingested 1 opportunities"
}
```

**Validations**:

- ✅ Opportunity created successfully
- ✅ All fields saved correctly
- ✅ Default values applied (view_count=0, application_count=0)

---

#### TC 7.1.2: Ingest Multiple Opportunities

**Request**: Array with 5 opportunities

**Expected Response** (200):

- ✅ All 5 opportunities ingested
- ✅ `ingested_count = 5`

---

#### TC 7.1.3: Ingest with Some Failures

**Request**: Array with 3 valid + 2 invalid opportunities

**Expected Response** (200):

- ✅ `ingested_count = 3`
- ✅ `failed_count = 2`
- ✅ `errors[]` contains error messages for failed ones
- ✅ Valid ones still ingested

---

#### TC 7.1.4: Ingest with Missing Required Fields

**Request**:

```json
{
  "source": "manual",
  "opportunities": [
    {
      "title": "",
      "type": "hackathon"
    }
  ]
}
```

**Expected Response** (200):

- ✅ `failed_count = 1`
- ✅ Error message: "Title is required"

---

#### TC 7.1.5: Ingest Empty Array

**Request**:

```json
{
  "source": "manual",
  "opportunities": []
}
```

**Expected Response** (400):

- ✅ Error: "At least one opportunity is required"

---

#### TC 7.1.6: Ingest Too Many (Over 100)

**Request**: Array with 101 opportunities

**Expected Response** (400):

- ✅ Error: "Maximum 100 opportunities per request"

---

#### TC 7.1.7: Ingest with Default Values

**Request**:

```json
{
  "source": "manual",
  "opportunities": [
    {
      "title": "Test",
      "type": "hackathon",
      "application_url": "https://example.com"
    }
  ]
}
```

**Expected Response** (200):

- ✅ Defaults applied:
  - `required_skills = []`
  - `category = []`
  - `experience_level_required = "any"`
  - `remote_eligible = false`
  - `deadline = null`
  - `prize_pool = null`

---

## Error Handling & Edge Cases

### Test 8.1: Input Validation

#### TC 8.1.1: Invalid UUID Format

**Request**: `GET /v1/developers/invalid-uuid`

**Expected Response** (400):

- ✅ Proper error message

---

#### TC 8.1.2: Invalid Enum Values

**Request**:

```json
{
  "experience_level": "super-expert" // invalid
}
```

**Expected Response** (400):

- ✅ Validation error

---

#### TC 8.1.3: Invalid Email Format

**Request**:

```json
{
  "email": "not-an-email"
}
```

**Expected Response** (400):

- ✅ Email validation error

---

#### TC 8.1.4: Negative Values

**Request**:

```json
{
  "rate_limit": -10
}
```

**Expected Response** (400):

- ✅ Min value validation

---

#### TC 8.1.5: Exceeding Max Values

**Request**: `GET /api:v1/opportunities_search?limit=200`

**Expected Response** (400):

- ✅ Max limit validation (max 100)

---

### Test 9.2: Edge Cases

#### TC 8.2.1: Empty Arrays

**Request**:

```json
{
  "skills": [],
  "interests": []
}
```

**Expected Response** (400):

- ✅ Validation prevents empty arrays

---

#### TC 8.2.2: Very Long Strings

**Request**:

```json
{
  "name": "<1000 character string>"
}
```

**Expected Response** (400):

- ✅ Max length validation (200 chars)

---

#### TC 8.2.3: Null vs Undefined Handling

**Request**:

```json
{
  "location": null,
  "willing_to_relocate": null
}
```

**Expected Response** (200/201):

- ✅ Null values handled correctly
- ✅ Optional fields work with null

---

#### TC 8.2.4: Expired Opportunities

**Request**: `GET /api:v1/opportunities_search`

**Expected Response** (200):

- ✅ Opportunities with `expires_at < now` are excluded
- ✅ Only active opportunities returned

---

#### TC 8.2.5: No Matching Opportunities

**Request**: `GET /api:v1/opportunities_search?skills=NonExistentSkill`

**Expected Response** (200):

- ✅ `total_count: 0`
- ✅ `opportunities: []`
- ✅ No errors

---

## Integration Tests

### Test 10.1: Complete User Flow

#### TC 9.1.1: End-to-End Developer Journey

**Steps**:

1. Generate API key
2. Register developer profile
3. Search opportunities (with developer_id for matching)
4. Get matching opportunities
5. Track view action
6. Get opportunity details
7. Track apply action
8. Check analytics

**Expected Results**:

- ✅ All steps complete successfully
- ✅ Data flows correctly between endpoints
- ✅ Match scores calculated correctly
- ✅ Analytics reflect tracked actions

---

#### TC 9.1.2: Bulk Data Workflow

**Steps**:

1. Bulk ingest opportunities
2. Search opportunities (verify ingested ones appear)
3. Register developer
4. Get matches (verify new opportunities included)
5. Check top opportunities analytics

**Expected Results**:

- ✅ Ingested opportunities searchable
- ✅ Matching works with new opportunities
- ✅ Analytics include new opportunities

---

## Performance Tests

### Test 11.1: Response Times

#### TC 11.1.1: Search Performance

**Request**: `GET /api:v1/opportunities_search` (with 28 opportunities)

**Expected Result**:

- ✅ Response time < 500ms

---

#### TC 10.1.2: Matching Performance

**Request**: `GET /api:v1/opportunities_matching?developer_id=<id>` (28 opportunities)

**Expected Result**:

- ✅ Response time < 1000ms (includes score calculation for all)

---

#### TC 11.1.3: Bulk Ingest Performance

**Request**: `POST /api:v1/opportunities_bulk_ingest` (50 opportunities)

**Expected Result**:

- ✅ Response time < 5000ms

---

### Test 10.2: Concurrent Requests

#### TC 10.2.1: Multiple Simultaneous Searches

**Action**: Send 10 concurrent search requests

**Expected Result**:

- ✅ All requests succeed
- ✅ No data corruption
- ✅ Response times acceptable

---

## Test Execution Checklist

### Pre-Testing Setup

- [ ] All tables created in Xano
- [ ] All API endpoints deployed
- [ ] Seed function executed (28 sample opportunities)
- [ ] Test API keys generated
- [ ] Test developer profiles created
- [ ] Postman/curl environment configured

### Test Execution Order

1. [ ] Database Schema Tests (Section 1)
2. [ ] Authentication Tests (Section 2)
3. [ ] Developer Profile Tests (Section 3)
4. [ ] Opportunity Search Tests (Section 4)
5. [ ] Matching Algorithm Tests (Section 5)
6. [ ] Analytics Tests (Section 6)
7. [ ] Admin & Seed Tests (Section 7)
8. [ ] Bulk Operations Tests (Section 8)
9. [ ] Error Handling Tests (Section 9)
10. [ ] Integration Tests (Section 10)
11. [ ] Performance Tests (Section 11)

### Test Results Tracking

- [ ] Document all test results
- [ ] Track pass/fail status for each test case
- [ ] Document any bugs found
- [ ] Verify fixes for failed tests
- [ ] Re-run failed tests after fixes

### Post-Testing

- [ ] Review all test results
- [ ] Fix any critical bugs
- [ ] Re-test fixed functionality
- [ ] Update documentation if needed
- [ ] Prepare test summary report

---

## Test Data Summary

### Sample Developers to Create

1. **Advanced Developer**

   - Skills: TypeScript, React, Node.js, AI/ML
   - Experience: advanced
   - Interests: AI, Backend, SaaS
   - Location: San Francisco, CA
   - Looking for: hackathons, jobs

2. **Beginner Developer**

   - Skills: JavaScript, HTML, CSS
   - Experience: beginner
   - Interests: Web Development, Frontend
   - Location: Remote
   - Looking for: learning, hackathons

3. **Expert Developer**

   - Skills: Python, TensorFlow, PyTorch, MLOps
   - Experience: expert
   - Interests: AI, Machine Learning, Data Science
   - Location: Seattle, WA
   - Willing to relocate: true
   - Looking for: jobs, grants

4. **Intermediate Developer**
   - Skills: Python, React, PostgreSQL, Docker
   - Experience: intermediate
   - Interests: Full Stack, Fintech, Backend, Frontend
   - Location: New York, NY
   - Looking for: jobs, hackathons, grants

### Expected Test Outcomes

- **Total Test Cases**: ~80+
- **Expected Pass Rate**: 100% (after fixes)
- **Critical Paths**: All must pass
- **Nice-to-Have**: Performance optimizations

---

## Notes

- All timestamps should be in ISO 8601 format
- All UUIDs should be valid UUID v4 format
- API keys should be stored securely (hashed)
- Rate limiting should be tested separately (if implemented)
- CORS headers should be verified (if applicable)
- Error messages should be user-friendly and consistent

---

**End of Test Plan**
