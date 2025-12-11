# Luna API Testing Guide

This document provides a comprehensive guide for testing the Luna API endpoints, including manual testing procedures and expected responses.

## Base URL

```
https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1
```

---

## Test Suite Overview

| # | Test Name | Endpoint | Method | Status |
|---|-----------|----------|--------|--------|
| 1 | Sync All Sources | `/admin_sync_sources` | POST | Required |
| 2 | Sync DEV.to Only | `/admin_sync_sources` | POST | Required |
| 3 | Sync RemoteOK Only | `/admin_sync_sources` | POST | Required |
| 4 | Search All Opportunities | `/opportunities_search` | GET | Required |
| 5 | Search Jobs Only | `/opportunities_search` | GET | Required |
| 6 | Search Hackathons Only | `/opportunities_search` | GET | Required |
| 7 | Register Developer | `/developers_register` | POST | Required |
| 8 | Get Developer Profile | `/developers_get` | GET | Required |
| 9 | Get Matched Opportunities | `/opportunities_matching` | GET | Required |
| 10 | Search Opportunities with Skills | `/opportunities_search` | GET | Required |

---

## 1. Data Source Sync Endpoints

### 1.1 Sync All Sources

Triggers synchronization from all configured external data sources (DEV.to and RemoteOK).

**Request:**
```http
POST /admin_sync_sources
Content-Type: application/json

{
  "source": "all",
  "limit": 30
}
```

**Expected Response (200 OK):**
```json
{
  "success": true,
  "sources_synced": 2,
  "total_ingested": 15,
  "results": [
    {
      "source": "dev_community",
      "articles_found": 10,
      "ingested_count": 10
    },
    {
      "source": "remoteok",
      "jobs_found": 5,
      "ingested_count": 5
    }
  ],
  "message": "Successfully synced 15 opportunities"
}
```

**Error Response (when source fails gracefully):**
```json
{
  "success": true,
  "sources_synced": 2,
  "total_ingested": 10,
  "results": [
    {
      "source": "dev_community",
      "articles_found": 10,
      "ingested_count": 10
    },
    {
      "source": "remoteok",
      "jobs_found": 0,
      "ingested_count": 0,
      "error": "Failed to fetch from RemoteOK API"
    }
  ],
  "message": "Successfully synced 10 opportunities"
}
```

**Test Assertions:**
- Status code is 200
- `success` is `true`
- `results` is an array

---

### 1.2 Sync DEV.to Only

Syncs opportunities from DEV.to community articles.

**Request:**
```http
POST /admin_sync_sources
Content-Type: application/json

{
  "source": "devto",
  "devto_tag": "hackathon",
  "limit": 30
}
```

**Expected Response (200 OK):**
```json
{
  "success": true,
  "sources_synced": 1,
  "total_ingested": 10,
  "results": [
    {
      "source": "dev_community",
      "articles_found": 10,
      "ingested_count": 10
    }
  ],
  "message": "Successfully synced 10 opportunities"
}
```

**Test Assertions:**
- Status code is 200
- Response contains `dev_community` source in results

---

### 1.3 Sync RemoteOK Only

Syncs remote job listings from RemoteOK.

**Request:**
```http
POST /admin_sync_sources
Content-Type: application/json

{
  "source": "remoteok",
  "limit": 30
}
```

**Expected Response (200 OK):**
```json
{
  "success": true,
  "sources_synced": 1,
  "total_ingested": 5,
  "results": [
    {
      "source": "remoteok",
      "jobs_found": 5,
      "ingested_count": 5
    }
  ],
  "message": "Successfully synced 5 opportunities"
}
```

**Test Assertions:**
- Status code is 200
- Response contains `remoteok` source in results

---

## 2. Opportunity Search Endpoints

### 2.1 Search All Opportunities

**Request:**
```http
GET /opportunities_search?limit=20
```

**Expected Response (200 OK):**
```json
{
  "success": true,
  "total_count": 50,
  "returned_count": 20,
  "offset": 0,
  "opportunities": [
    {
      "id": "uuid",
      "title": "AI Hackathon 2025",
      "type": "hackathon",
      "description": "...",
      "required_skills": ["Python", "TensorFlow"],
      "experience_level_required": "intermediate",
      "category": ["AI", "ML"],
      "location": "Remote",
      "remote_eligible": true,
      "deadline": 1735689600,
      "application_url": "https://...",
      "source": "dev_community"
    }
  ]
}
```

**Test Assertions:**
- Status code is 200
- `opportunities` array exists and has items

---

### 2.2 Search Jobs Only

**Request:**
```http
GET /opportunities_search?type=job&limit=10
```

**Test Assertions:**
- Status code is 200
- All returned opportunities have `type: "job"`

---

### 2.3 Search Hackathons Only

**Request:**
```http
GET /opportunities_search?type=hackathon&limit=10
```

**Test Assertions:**
- Status code is 200
- All returned opportunities have `type: "hackathon"`

---

### 2.4 Search with Skills Filter

**Request:**
```http
GET /opportunities_search?skills=Python&developer_id={developer_id}&limit=5
```

**Test Assertions:**
- Status code is 200
- Results include opportunities matching Python skill

---

## 3. Developer Management Endpoints

### 3.1 Register Developer

**Request:**
```http
POST /developers_register
Content-Type: application/json

{
  "email": "test@example.com",
  "name": "Test Developer",
  "skills": ["Python", "JavaScript", "React"],
  "experience_level": "intermediate",
  "interests": ["AI", "Web Development", "Open Source"],
  "location": "San Francisco, CA",
  "willing_to_relocate": true,
  "looking_for": ["hackathon", "job"]
}
```

**Expected Response (200 OK):**
```json
{
  "success": true,
  "developer_id": "uuid-here",
  "message": "Developer profile created successfully"
}
```

**Test Assertions:**
- Status code is 200
- `developer_id` is returned

---

### 3.2 Get Developer Profile

**Request:**
```http
GET /developers_get?developer_id={developer_id}
```

**Expected Response (200 OK):**
```json
{
  "id": "uuid",
  "email": "test@example.com",
  "name": "Test Developer",
  "skills": ["Python", "JavaScript", "React"],
  "experience_level": "intermediate",
  "interests": ["AI", "Web Development", "Open Source"],
  "location": "San Francisco, CA",
  "willing_to_relocate": true,
  "looking_for": ["hackathon", "job"],
  "created_at": 1702300000,
  "updated_at": 1702300000
}
```

**Test Assertions:**
- Status code is 200
- Response contains developer data with all expected fields

---

## 4. Opportunity Matching Endpoint

### 4.1 Get Matched Opportunities

Returns opportunities ranked by match score based on the developer's profile.

**Request:**
```http
GET /opportunities_matching?developer_id={developer_id}&limit=5
```

**Expected Response (200 OK):**
```json
{
  "success": true,
  "developer_id": "uuid",
  "developer_name": "Test Developer",
  "total_matches": 5,
  "min_match_score": 50,
  "matches": [
    {
      "opportunity": {
        "id": "uuid",
        "title": "Python AI Challenge",
        "type": "hackathon"
      },
      "match_score": 85,
      "match_reasons": [
        "Skills match: Python, JavaScript",
        "Experience level matches requirement",
        "Interests align with category"
      ]
    }
  ]
}
```

**Test Assertions:**
- Status code is 200
- `matches` array contains items with `match_score`

---

## 5. Running Tests

### Using Postman

1. Import the collection from `postman_integration_tests.json`
2. Set environment variables if needed
3. Run the collection using Postman Runner

### Using cURL

```bash
# Sync all sources
curl -X POST "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/admin_sync_sources" \
  -H "Content-Type: application/json" \
  -d '{"source": "all", "limit": 30}'

# Search opportunities
curl "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/opportunities_search?limit=10"

# Register developer
curl -X POST "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/developers_register" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "name": "Test Dev",
    "skills": ["Python"],
    "experience_level": "intermediate",
    "interests": ["AI"]
  }'
```

---

## 6. Test Results Summary

Latest test run: **2025-12-11T14:18:47.093Z**

| Metric | Value |
|--------|-------|
| Total Tests | 21 |
| Passed | 21 |
| Failed | 0 |
| Total Time | 8.8s |

### Individual Test Results

| Test | Status | Response Time |
|------|--------|---------------|
| 1. Sync All Sources | PASS | 2778ms |
| 2. Sync DEV.to Only | PASS | 524ms |
| 3. Sync RemoteOK Only | PASS | 913ms |
| 4. Search All Opportunities | PASS | 910ms |
| 5. Search Jobs Only | PASS | 456ms |
| 6. Search Hackathons Only | PASS | 439ms |
| 7. Register Developer | PASS | 322ms |
| 8. Get Developer Profile | PASS | 284ms |
| 9. Get Matched Opportunities | PASS | 1541ms |
| 10. Search Opportunities (with skills) | PASS | 659ms |

---

## 7. Error Handling

The API now handles errors gracefully:

- **External API failures**: Returns 200 with error details in the results array instead of 500
- **Invalid inputs**: Returns 400 with descriptive error messages
- **Not found**: Returns 404 for missing resources

Example graceful error response:
```json
{
  "success": true,
  "results": [
    {
      "source": "remoteok",
      "jobs_found": 0,
      "ingested_count": 0,
      "error": "Failed to fetch from RemoteOK API"
    }
  ]
}
```

---

## 8. Data Sources

| Source | API URL | Type | Status |
|--------|---------|------|--------|
| DEV.to | `https://dev.to/api/articles` | Hackathons/Articles | Active |
| RemoteOK | `https://remoteok.com/api` | Remote Jobs | Active |

---

## 9. Troubleshooting

### Common Issues

1. **RemoteOK sync returns 0 jobs**
   - RemoteOK may rate-limit requests
   - The API handles this gracefully and returns error details

2. **Slow response times for matching**
   - Matching involves scoring each opportunity against the developer profile
   - Expected response time: 1-2 seconds for large datasets

3. **Duplicate opportunities after sync**
   - The ingest function does not currently dedupe
   - Consider clearing old data before re-syncing

### Debug Logging

Check Xano's debug logs for detailed sync information:
```
"DEV.to sync complete: fetched 30 articles, ingested 30 opportunities"
"RemoteOK sync complete: processed 25 jobs, ingested 25"
```
