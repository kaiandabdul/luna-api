# 🚀 Developer Opportunity Aggregator API

**A smart API that matches developers with the perfect hackathons, jobs, grants, and learning opportunities.**

[![API Status](https://img.shields.io/badge/status-live-brightgreen)](https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1)
[![OpenAPI](https://img.shields.io/badge/OpenAPI-3.1-blue)](./openapi.json)

---

## 🎯 What is this?

Stop searching 10+ platforms for opportunities! This API aggregates hackathons, jobs, grants, scholarships, and learning resources in one place, then uses **AI-powered matching** to rank opportunities based on your skills, experience, and interests.

### Key Features

- 🔍 **Smart Search** - Filter by type, skills, experience level, location
- 🎯 **AI Matching** - Get opportunities ranked by how well they fit YOUR profile
- 📊 **Analytics** - Track views, applications, and trending opportunities
- ⚡ **Fast** - All endpoints respond in <500ms
- 📖 **Well Documented** - OpenAPI spec + Postman collection included

---

## 🏃 Quick Start (5 minutes)

### Base URL

```
https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1
```

### 1. Register as a Developer

```bash
curl -X POST "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/developers_register" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "you@example.com",
    "name": "Your Name",
    "skills": ["TypeScript", "React", "Python"],
    "experience_level": "advanced",
    "interests": ["AI", "Backend", "SaaS"],
    "location": "San Francisco, CA",
    "looking_for": ["hackathons", "jobs"]
  }'
```

Response:

```json
{
  "success": true,
  "developer_id": "your-uuid-here",
  "message": "Profile created successfully"
}
```

### 2. Search Opportunities

```bash
# Basic search
curl "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/opportunities_search"

# Filter by type and skills
curl "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/opportunities_search?type=hackathon&skills=Python,AI"

# Get matches with scores (requires developer_id)
curl "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/opportunities_search?developer_id=YOUR_ID&limit=5"
```

### 3. Get Personalized Matches

```bash
curl "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/opportunities_matching?developer_id=YOUR_ID"
```

Response includes match scores and reasons:

```json
{
  "success": true,
  "matches": [
    {
      "title": "AI Hackathon 2025",
      "match_score": 92,
      "match_reasons": [
        "Matches 3/4 required skills (TypeScript, Python, AI/ML)",
        "Experience level is perfect fit",
        "Aligns with 2/3 interests"
      ]
    }
  ]
}
```

---

## 📚 API Reference

### Developer Endpoints

| Method | Endpoint                        | Description              |
| ------ | ------------------------------- | ------------------------ |
| POST   | `/developers_register`          | Create developer profile |
| GET    | `/developers_get?developer_id=` | Get profile              |
| PUT    | `/developers_update`            | Update profile           |

### Opportunity Endpoints

| Method | Endpoint                                | Description               |
| ------ | --------------------------------------- | ------------------------- |
| GET    | `/opportunities_search`                 | Search with filters       |
| GET    | `/opportunities_get?opportunity_id=`    | Get details               |
| GET    | `/opportunities_matching?developer_id=` | Get matched opportunities |
| POST   | `/opportunities_bulk_ingest`            | Bulk import               |

### Analytics Endpoints

| Method | Endpoint                       | Description                |
| ------ | ------------------------------ | -------------------------- |
| POST   | `/matches_track`               | Track view/apply actions   |
| GET    | `/analytics_top_opportunities` | Get trending opportunities |

### Auth Endpoints

| Method | Endpoint                   | Description      |
| ------ | -------------------------- | ---------------- |
| POST   | `/auth_generate_key`       | Generate API key |
| GET    | `/auth_keys?developer_id=` | List keys        |
| DELETE | `/auth_revoke_key?key_id=` | Revoke key       |

---

## 🧠 How Matching Works

The matching algorithm scores opportunities (0-100) using:

| Component          | Weight | Description                                |
| ------------------ | ------ | ------------------------------------------ |
| **Skills**         | 40%    | Matches your skills to required skills     |
| **Experience**     | 30%    | Your level vs required level               |
| **Interests**      | 20%    | Your interests vs opportunity categories   |
| **Location**       | 10%    | Remote eligibility, relocation willingness |
| **Deadline Bonus** | +5     | If deadline is within 3 days               |

---

## 📦 Opportunity Types

- `hackathon` - Coding competitions and hackathons
- `job` - Developer job listings
- `grant` - Funding opportunities
- `scholarship` - Educational scholarships
- `learning_resource` - Courses and tutorials
- `competition` - Non-hackathon competitions

---

## 🔧 Files Included

| File                      | Description                           |
| ------------------------- | ------------------------------------- |
| `openapi.json`            | OpenAPI 3.1 specification             |
| `postman_collection.json` | Postman collection with all endpoints |
| `TEST_PLAN.md`            | Comprehensive test plan (80+ tests)   |
| `TESTING_QUICK_START.md`  | Quick testing guide                   |

---

## 🚀 Built With

- **[Xano](https://xano.com)** - No-code backend
- **AI-Powered** - Smart matching algorithm
- **3 Days** - From idea to production

---

## 📄 License

MIT License - feel free to use this API for your own projects!

---

**Made for the Xano AI-Powered Backend Challenge 2025** 🏆
