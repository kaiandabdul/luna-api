# Quick Start Testing Guide

This is a condensed guide for quickly testing the Luna API. For comprehensive testing, see [TEST_PLAN.md](./TEST_PLAN.md).

## Prerequisites

1. **Push all changes to Xano**

   ```bash
   # Ensure all tables, functions, and APIs are synced
   ```

2. **Seed sample data**

   ```bash
   POST /api:v1/admin_seed
   Body: {"clear_existing": true}
   ```

3. **Generate test API key**
   ```bash
   POST /api:v1/auth_generate_key
   Body: {"name": "Test Key", "rate_limit": 1000}
   # Save the api_key from response
   ```

## Important Notes

### API Group Structure

**Xano does not support nested API groups.** All endpoints must be directly in the API group folder (`apis/v1/`), not in subfolders.

All endpoints are in the `v1` API group with prefixed names to maintain logical organization:

- **v1** API group contains all endpoints:
  - `admin_seed` - Seed sample opportunities
  - `auth_generate_key` - Generate API key
  - `auth_keys` - List API keys
  - `auth_revoke_key` - Revoke API key
  - `developers_register` - Register developer
  - `developers_get` - Get developer profile
  - `developers_update` - Update developer profile
  - `opportunities_search` - Search opportunities
  - `opportunities_get` - Get opportunity details
  - `opportunities_matching` - Get matched opportunities
  - `opportunities_bulk_ingest` - Bulk ingest opportunities
  - `matches_track` - Track view/apply actions
  - `analytics_top_opportunities` - Get top opportunities

All endpoints are accessed using the `/api:v1/` prefix followed by the endpoint name (note the colon, not slash).

### URL Path Format

**Important**: Always use **forward slashes** (`/`) in API URLs, not backslashes (`\`).

✅ **Correct**: `POST /api:v1/admin_seed` or `https://your-workspace.xano.io/api:v1/admin_seed`  
❌ **Incorrect**: `/api/v1/admin_seed` or `v1\\admin_seed`

**Note**: Xano uses a **colon (`:`)** to separate the API group, not a slash (`/`).

The error `"Invalid api query: v1\\admin\\seed"` occurred because Xano doesn't support nested API groups. Endpoints in subfolders create separate API groups instead of nested ones.

## Quick Test Sequence

### 1. Setup (5 minutes)

```bash
# 1. Seed opportunities
curl -X POST "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/admin_seed" \
  -H "Content-Type: application/json" \
  -d '{"clear_existing": true}'

# 2. Generate API key
curl -X POST "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/auth_generate_key" \
  -H "Content-Type: application/json" \
  -d '{"name": "Test Key", "rate_limit": 1000}'
# Save API_KEY from response

# 3. Register test developer
curl -X POST "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/developers_register" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "name": "Test Developer",
    "skills": ["TypeScript", "React", "Node.js"],
    "experience_level": "advanced",
    "interests": ["AI", "Backend", "SaaS"],
    "location": "San Francisco, CA",
    "willing_to_relocate": false,
    "looking_for": ["hackathons", "jobs"]
  }'
# Save DEVELOPER_ID from response
```

### 2. Core Functionality Tests (10 minutes)

#### Test 2.1: Search Opportunities

```bash
curl "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/opportunities_search?limit=5"
```

✅ **Expected**: Returns 5 opportunities with all fields

#### Test 2.2: Search with Filters

```bash
curl "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/opportunities_search?type=hackathon&skills=Python&limit=5"
```

✅ **Expected**: Only Python hackathons returned

#### Test 2.3: Search with Smart Matching

```bash
curl "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/opportunities_search?developer_id=$DEVELOPER_ID&limit=5"
```

✅ **Expected**: Each opportunity has `match_score` and `match_reasons`

#### Test 2.4: Get Matching Opportunities

```bash
curl "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/opportunities_matching?developer_id=$DEVELOPER_ID&limit=5"
```

✅ **Expected**: Opportunities sorted by match_score, all >= 50

#### Test 2.5: Get Developer Profile

```bash
curl "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/developers_get?developer_id=$DEVELOPER_ID"
```

✅ **Expected**: Returns developer profile with all fields

#### Test 2.6: Update Developer

```bash
curl -X PUT "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/developers_update" \
  -H "Content-Type: application/json" \
  -d '{
    "developer_id": "$DEVELOPER_ID",
    "skills": ["TypeScript", "React", "Vue", "Next.js"]
  }'
```

✅ **Expected**: Skills updated, `updated_fields` includes "skills"

#### Test 2.7: Get Opportunity Details

```bash
# Get an opportunity ID from search results first
curl "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/opportunities_get?opportunity_id=$OPPORTUNITY_ID"
```

✅ **Expected**: Full opportunity details, `view_count` incremented

#### Test 2.8: Track View Action

```bash
curl -X POST "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/matches_track" \
  -H "Content-Type: application/json" \
  -d '{
    "developer_id": "$DEVELOPER_ID",
    "opportunity_id": "$OPPORTUNITY_ID",
    "action": "viewed"
  }'
```

✅ **Expected**: Match record created/updated with `viewed_at`

#### Test 2.9: Track Apply Action

```bash
curl -X POST "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/matches_track" \
  -H "Content-Type: application/json" \
  -d '{
    "developer_id": "$DEVELOPER_ID",
    "opportunity_id": "$OPPORTUNITY_ID",
    "action": "applied"
  }'
```

✅ **Expected**: `applied_at` set, opportunity `application_count` incremented

#### Test 2.10: Top Opportunities Analytics

```bash
curl "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/analytics_top_opportunities?limit=5"
```

✅ **Expected**: Top opportunities by engagement_score

### 3. Error Handling Tests (5 minutes)

#### Test 3.1: Invalid Developer ID

```bash
curl "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/developers_get?developer_id=invalid-uuid"
```

✅ **Expected**: 404 error with message

#### Test 3.2: Duplicate Email Registration

```bash
curl -X POST "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/developers_register" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",  # Same as before
    "name": "Another Developer",
    "skills": ["Python"],
    "experience_level": "beginner",
    "interests": ["AI"]
  }'
```

✅ **Expected**: 400 error - "A developer with this email already exists"

#### Test 3.3: Empty Skills Array

```bash
curl -X POST "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/developers_register" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test2@example.com",
    "name": "Test",
    "skills": [],
    "experience_level": "beginner",
    "interests": ["Web"]
  }'
```

✅ **Expected**: 400 error - "At least one skill is required"

### 4. Matching Algorithm Validation (5 minutes)

#### Test 4.1: Perfect Match

Create a developer with skills that exactly match an opportunity:

```bash
# Register developer with specific skills
# Search for opportunities requiring those exact skills
# Verify match_score is high (80-100)
```

#### Test 4.2: Partial Match

Create a developer with 2/4 required skills:

```bash
# Verify match_score reflects partial match
# Verify reason_matched explains the match
```

#### Test 4.3: Remote Matching

```bash
# Search for remote opportunities
# Verify remote_eligible opportunities get full location points
```

#### Test 4.4: Deadline Bonus

```bash
# Find opportunity with deadline < 3 days away
# Verify +5 bonus points added
# Verify reason includes deadline warning
```

### 5. Bulk Operations (5 minutes)

#### Test 5.1: Bulk Ingest

```bash
curl -X POST "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/opportunities_bulk_ingest" \
  -H "Content-Type: application/json" \
  -d '{
    "source": "manual",
    "opportunities": [
      {
        "title": "Test Opportunity",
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
  }'
```

✅ **Expected**: Opportunity ingested successfully

#### Test 5.2: Bulk Ingest with Errors

```bash
# Send array with 1 valid + 1 invalid opportunity
# Verify valid one ingested, invalid one failed
# Verify errors array contains error message
```

## Critical Path Checklist

Before considering the API production-ready, verify:

- [ ] **Database Schema**: All 4 tables exist with correct fields
- [ ] **Seed Function**: Creates 28 sample opportunities
- [ ] **Developer Registration**: Can create and retrieve profiles
- [ ] **Opportunity Search**: Returns filtered results correctly
- [ ] **Smart Matching**: Match scores calculated (0-100 range)
- [ ] **Matching Endpoint**: Returns opportunities sorted by score
- [ ] **Tracking**: View/apply actions create/update match records
- [ ] **Analytics**: Top opportunities calculated correctly
- [ ] **Error Handling**: Proper error messages for invalid inputs
- [ ] **Bulk Ingest**: Can ingest multiple opportunities

## Common Issues to Check

1. **Match Scores Not Appearing**

   - Verify `function.run "matching/calculate_match_score"` path is correct
   - Check function inputs match expected format

2. **Search Not Filtering**

   - Verify `text.icontains` statements (not `|icontains:$variable`)
   - Check array intersection logic

3. **Location Matching Failing**

   - Verify `text.icontains` used for location matching
   - Check case-insensitive comparison

4. **Empty Results**

   - Verify opportunities are not expired (`expires_at > now`)
   - Check filters are not too restrictive

5. **API Key Issues**
   - Verify key hash is stored (not plain text)
   - Check revoked keys are excluded

## Troubleshooting: "Invalid api query" Error with Backslashes

### Error Message

```
{
    "code": "ERROR_FATAL",
    "message": "Invalid api query: v1\\admin\\seed"
}
```

### Solution Steps

#### Step 1: Verify API Group Structure

Check that your API group file has the correct canonical name:

**File**: `apis/v1/api_group.xs`

```xs
api_group v1 {
  canonical = "v1"  // Must be "v1", not "v_1"
}
```

#### Step 2: Verify Endpoint Configuration

**File**: `apis/v1/admin_seed.xs`

```xs
query admin_seed verb=POST {
  // ... rest of configuration
}
```

Ensure:

- Query name matches file name: `admin_seed` (with underscore)
- HTTP verb is `POST`
- File is directly in `apis/v1/` folder (no subfolders)
- All endpoints use prefixed names (e.g., `admin_seed`, `auth_generate_key`)

#### Step 3: Push Changes to Xano

After verifying the files:

1. **Push all changes** to Xano workspace
2. **Wait 10-30 seconds** for Xano to process the changes
3. **Verify in Xano Dashboard**:
   - Go to API Groups section
   - Check that `v1` group exists
   - Verify all endpoints are listed directly under `v1` (not in subfolders)
   - Check endpoint names: `admin_seed`, `auth_generate_key`, `developers_register`, etc.

#### Step 4: Clear Xano Cache (if needed)

If the error persists after pushing:

1. **Refresh Xano Dashboard** - Hard refresh (Ctrl+F5 or Cmd+Shift+R)
2. **Check API Group Status** - Ensure all groups show as synced
3. **Re-sync if needed** - Some Xano workspaces may need manual re-sync

#### Step 5: Verify Endpoint URL

The correct URL format should be:

✅ **Correct**: `https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/admin_seed`

Key points:

- Use **colon (`:`)** to separate API group: `/api:v1/` not `/api/v1/`
- Use forward slashes (`/`) not backslashes (`\`)
- Use lowercase: `v1` not `V1` or `v_1`
- Endpoint name uses underscore: `admin_seed` (matches query name)
- No nested paths - all endpoints are directly under `/api:v1/`

#### Step 6: Test with curl

```bash
curl -X POST "https://xmsx-hkkx-nz6p.n7e.xano.io/api:v1/admin_seed" \
  -H "Content-Type: application/json" \
  -d '{"clear_existing": true}'
```

### If Error Persists

If you've completed all steps and the error still occurs:

1. **Check Xano Dashboard**:

   - Navigate to API Groups → v1
   - Verify all endpoints are listed directly under v1 (not in subfolders)
   - Check that endpoint names match: `admin_seed`, `auth_generate_key`, etc.
   - Check if there are any error indicators

2. **Verify Instance URL**:

   - Confirm you're using the correct Xano instance URL
   - Check if you're on the correct branch/environment
   - Verify the endpoint name in URL matches the query name exactly

3. **Check Xano Logs**:

   - Review Xano dashboard logs for more detailed error information
   - Look for any sync or deployment errors
   - Verify all files were pushed successfully

4. **Verify File Structure**:
   - Ensure all endpoint files are directly in `apis/v1/` folder
   - No subfolders should exist (admin/, auth/, etc.)
   - Query names should match file names (e.g., `admin_seed` in `admin_seed.xs`)

### Prevention

To avoid this error in the future:

- **Never use subfolders** - All endpoints must be directly in the API group folder
- Always use forward slashes in URLs
- Ensure query names match file names (e.g., `admin_seed` query in `admin_seed.xs`)
- Use prefixed names to maintain logical grouping (e.g., `admin_seed`, `auth_generate_key`)
- Push changes immediately after restructuring
- Verify all endpoints appear in Xano dashboard under the v1 group

## Test Results Template

```
Date: __________
Tester: __________
Environment: __________

Critical Path Tests:
[ ] Seed data created (28 opportunities)
[ ] Developer registration works
[ ] Search returns results
[ ] Smart matching calculates scores
[ ] Matching endpoint returns sorted results
[ ] Tracking creates match records
[ ] Analytics calculates engagement
[ ] Error handling works

Issues Found:
1. __________
2. __________

Status: [ ] Ready for Production [ ] Needs Fixes
```

## Next Steps

After completing quick tests:

1. **Run Full Test Plan**: Execute all test cases in [TEST_PLAN.md](./TEST_PLAN.md)
2. **Fix Critical Issues**: Address any failures in critical paths
3. **Performance Testing**: Verify response times are acceptable
4. **Documentation**: Update API documentation with any changes
5. **Production Deployment**: Deploy to production environment

---

**Estimated Total Testing Time**: 30-45 minutes for quick tests, 2-3 hours for full test plan
