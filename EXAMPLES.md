# Usage Examples

Real-world examples of using the Google Cloud Identity Token credential in n8n workflows.

## Table of Contents

1. [Basic Cloud Run API Call](#1-basic-cloud-run-api-call)
2. [Cloud Function Invocation](#2-cloud-function-invocation)
3. [POST Request with JSON Body](#3-post-request-with-json-body)
4. [Calling Multiple Protected Services](#4-calling-multiple-protected-services)
5. [Error Handling Workflow](#5-error-handling-workflow)
6. [Scheduled Data Sync](#6-scheduled-data-sync)
7. [Webhook to Cloud Run Pipeline](#7-webhook-to-cloud-run-pipeline)
8. [Testing with gcloud CLI](#8-testing-with-gcloud-cli)

---

## 1. Basic Cloud Run API Call

The simplest use case: fetch data from a protected Cloud Run service.

### Scenario
You have a Cloud Run service that exposes a REST API and requires authentication.

### n8n Workflow

```
[Schedule Trigger] → [HTTP Request] → [Set]
```

### Configuration

**HTTP Request Node:**
```json
{
  "method": "GET",
  "url": "https://my-api-service-abc123.run.app/api/v1/users",
  "authentication": "predefinedCredentialType",
  "nodeCredentialType": "googleCloudIdentityTokenApi",
  "options": {}
}
```

**Credential Configuration:**
```
Service Account JSON: [Your SA JSON]
Target Audience: https://my-api-service-abc123.run.app
```

### Expected Response

```json
{
  "users": [
    {"id": 1, "name": "Alice"},
    {"id": 2, "name": "Bob"}
  ]
}
```

---

## 2. Cloud Function Invocation

Call a Cloud Function with authentication.

### Scenario
You have a Cloud Function that processes data and needs to be triggered from n8n.

### n8n Workflow

```
[Manual Trigger] → [HTTP Request: Invoke Function] → [Code: Process Response]
```

### Configuration

**HTTP Request Node:**
```json
{
  "method": "POST",
  "url": "https://us-central1-my-project.cloudfunctions.net/processData",
  "authentication": "predefinedCredentialType",
  "nodeCredentialType": "googleCloudIdentityTokenApi",
  "sendBody": true,
  "bodyParameters": {
    "parameters": [
      {
        "name": "data",
        "value": "={{ $json.inputData }}"
      }
    ]
  }
}
```

**Credential Configuration:**
```
Service Account JSON: [Your SA JSON]
Target Audience: https://us-central1-my-project.cloudfunctions.net/processData
```

### gcloud Setup

```bash
# Deploy function with authentication
gcloud functions deploy processData \
  --runtime=nodejs18 \
  --trigger-http \
  --region=us-central1 \
  --no-allow-unauthenticated

# Grant invoker permission to service account
gcloud functions add-iam-policy-binding processData \
  --region=us-central1 \
  --member="serviceAccount:n8n-sa@my-project.iam.gserviceaccount.com" \
  --role="roles/cloudfunctions.invoker"
```

---

## 3. POST Request with JSON Body

Send structured data to a protected API.

### Scenario
Create a new resource on your Cloud Run backend API.

### n8n Workflow

```
[Webhook] → [Function: Validate] → [HTTP Request: Create User] → [Respond to Webhook]
```

### Configuration

**HTTP Request Node:**
```json
{
  "method": "POST",
  "url": "https://user-service-xyz.run.app/api/users",
  "authentication": "predefinedCredentialType",
  "nodeCredentialType": "googleCloudIdentityTokenApi",
  "sendBody": true,
  "contentType": "json",
  "bodyParametersJson": "={{ JSON.stringify({\n  \"name\": $json.name,\n  \"email\": $json.email,\n  \"role\": \"user\"\n}) }}"
}
```

**Example Input:**
```json
{
  "name": "John Doe",
  "email": "john@example.com"
}
```

**Example Output:**
```json
{
  "id": "user_123",
  "name": "John Doe",
  "email": "john@example.com",
  "role": "user",
  "created_at": "2025-01-15T10:30:00Z"
}
```

---

## 4. Calling Multiple Protected Services

Use different credentials for different services in the same workflow.

### Scenario
Your workflow needs to call two different Cloud Run services, each requiring its own identity token.

### n8n Workflow

```
[Trigger]
   ├─→ [HTTP Request: Service A] → [Process A]
   └─→ [HTTP Request: Service B] → [Process B]
         └─→ [Merge]
```

### Credentials Setup

**Credential 1: "Service A Identity Token"**
```
Name: Service A Token
Target Audience: https://service-a-abc.run.app
Service Account JSON: [SA JSON]
```

**Credential 2: "Service B Identity Token"**
```
Name: Service B Token
Target Audience: https://service-b-xyz.run.app
Service Account JSON: [SA JSON]
```

### HTTP Request Node A:
```json
{
  "url": "https://service-a-abc.run.app/api/data",
  "credential": "Service A Token"
}
```

### HTTP Request Node B:
```json
{
  "url": "https://service-b-xyz.run.app/api/info",
  "credential": "Service B Token"
}
```

---

## 5. Error Handling Workflow

Properly handle authentication and API errors.

### n8n Workflow

```
[Trigger]
  → [HTTP Request] (with error handling)
      ├─ On Success → [Process Data]
      └─ On Error → [Function: Log Error] → [Send Notification]
```

### Configuration

**HTTP Request Node Settings:**
```json
{
  "url": "https://my-service.run.app/api/endpoint",
  "authentication": "predefinedCredentialType",
  "nodeCredentialType": "googleCloudIdentityTokenApi",
  "options": {
    "response": {
      "response": {
        "fullResponse": true
      }
    },
    "timeout": 30000
  }
}
```

**Error Handler Function Node:**
```javascript
// Check the error type
const error = $input.item.json.error;
const statusCode = error.httpCode;

let errorMessage = "Unknown error";

if (statusCode === 401) {
  errorMessage = "Authentication failed. Check service account permissions.";
} else if (statusCode === 403) {
  errorMessage = "Forbidden. Service account needs 'roles/run.invoker' role.";
} else if (statusCode === 404) {
  errorMessage = "Endpoint not found. Check the URL.";
} else if (statusCode >= 500) {
  errorMessage = "Server error. The service might be down.";
}

return {
  statusCode,
  errorMessage,
  timestamp: new Date().toISOString(),
  details: error
};
```

---

## 6. Scheduled Data Sync

Periodically sync data from a protected Cloud Run service to your database.

### Scenario
Every hour, fetch updated records from Cloud Run and store them in your database.

### n8n Workflow

```
[Cron: Every hour]
  → [HTTP Request: Fetch Updates]
  → [Function: Transform Data]
  → [Postgres: Upsert Records]
  → [Slack: Send Summary]
```

### Configuration

**Cron Trigger:**
```
Cron Expression: 0 * * * *  (every hour)
```

**HTTP Request Node:**
```json
{
  "method": "GET",
  "url": "https://data-sync-service.run.app/api/updates",
  "authentication": "predefinedCredentialType",
  "nodeCredentialType": "googleCloudIdentityTokenApi",
  "qs": {
    "since": "={{ $now.minus({hours: 1}).toISO() }}"
  }
}
```

**Transform Function:**
```javascript
// Transform Cloud Run response to database format
return $input.all().map(item => ({
  id: item.json.id,
  data: item.json.content,
  updated_at: item.json.timestamp,
  synced_at: new Date().toISOString()
}));
```

---

## 7. Webhook to Cloud Run Pipeline

Receive a webhook, process it, and forward to Cloud Run.

### Scenario
External service sends webhooks to n8n, which validates and forwards them to your Cloud Run backend.

### n8n Workflow

```
[Webhook Trigger]
  → [Function: Validate Payload]
  → [If: Valid?]
      ├─ True → [HTTP Request: Forward to Cloud Run]
      │           → [Respond: Success]
      └─ False → [Respond: Error]
```

### Configuration

**Webhook Trigger:**
```json
{
  "httpMethod": "POST",
  "path": "my-webhook",
  "responseMode": "lastNode"
}
```

**Validation Function:**
```javascript
const payload = $input.first().json;

// Validate required fields
const requiredFields = ['event_type', 'data', 'timestamp'];
const isValid = requiredFields.every(field => payload[field] !== undefined);

if (!isValid) {
  throw new Error('Missing required fields');
}

// Add metadata
return {
  ...payload,
  processed_by: 'n8n',
  received_at: new Date().toISOString()
};
```

**HTTP Request to Cloud Run:**
```json
{
  "method": "POST",
  "url": "https://webhook-processor.run.app/api/events",
  "authentication": "predefinedCredentialType",
  "nodeCredentialType": "googleCloudIdentityTokenApi",
  "bodyParametersJson": "={{ JSON.stringify($json) }}"
}
```

---

## 8. Testing with gcloud CLI

Before building n8n workflows, test your setup with gcloud.

### Test Identity Token Generation

```bash
# Set variables
PROJECT_ID="my-project"
SERVICE_ACCOUNT="n8n-sa@my-project.iam.gserviceaccount.com"
TARGET_AUDIENCE="https://my-service-xyz.run.app"

# Generate identity token
TOKEN=$(gcloud auth print-identity-token \
  --audiences=$TARGET_AUDIENCE \
  --impersonate-service-account=$SERVICE_ACCOUNT)

echo "Token: $TOKEN"
```

### Test API Call

```bash
# Make authenticated request
curl -H "Authorization: Bearer $TOKEN" \
  $TARGET_AUDIENCE/api/test

# With verbose output
curl -v -H "Authorization: Bearer $TOKEN" \
  $TARGET_AUDIENCE/api/test
```

### Decode and Inspect Token

```bash
# Install jq if needed: sudo apt-get install jq

# Decode token payload
echo $TOKEN | cut -d. -f2 | base64 -d | jq

# Output example:
# {
#   "iss": "https://accounts.google.com",
#   "sub": "103584029384756284756",
#   "aud": "https://my-service-xyz.run.app",
#   "iat": 1234567890,
#   "exp": 1234571490,
#   "email": "n8n-sa@my-project.iam.gserviceaccount.com"
# }
```

### Test Different Endpoints

```bash
# GET request
curl -H "Authorization: Bearer $TOKEN" \
  "$TARGET_AUDIENCE/api/users"

# POST request
curl -X POST \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"name":"test","value":123}' \
  "$TARGET_AUDIENCE/api/data"

# PUT request
curl -X PUT \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"status":"updated"}' \
  "$TARGET_AUDIENCE/api/resource/123"

# DELETE request
curl -X DELETE \
  -H "Authorization: Bearer $TOKEN" \
  "$TARGET_AUDIENCE/api/resource/123"
```

### Verify IAM Permissions

```bash
# Check Cloud Run service IAM policy
gcloud run services get-iam-policy SERVICE_NAME \
  --region=REGION \
  --format=json

# Add invoker role if missing
gcloud run services add-iam-policy-binding SERVICE_NAME \
  --region=REGION \
  --member="serviceAccount:$SERVICE_ACCOUNT" \
  --role="roles/run.invoker"

# For Cloud Functions
gcloud functions get-iam-policy FUNCTION_NAME \
  --region=REGION

gcloud functions add-iam-policy-binding FUNCTION_NAME \
  --region=REGION \
  --member="serviceAccount:$SERVICE_ACCOUNT" \
  --role="roles/cloudfunctions.invoker"
```

---

## Advanced Patterns

### Pattern 1: Retry with Exponential Backoff

```
[HTTP Request]
  → On Error → [Wait: 1s] → [HTTP Request Retry]
      → On Error → [Wait: 2s] → [HTTP Request Retry]
          → On Error → [Send Alert]
```

### Pattern 2: Rate Limiting

```
[Loop Over Items]
  → [HTTP Request with Identity Token]
  → [Wait: 100ms]  // Rate limit
```

### Pattern 3: Parallel Requests

```
[Split In Batches: 5]
  → [HTTP Request with Identity Token]
  → [Aggregate Results]
```

### Pattern 4: Cache Response

```
[HTTP Request]
  → [Redis: Cache Response]
  → [Set: Add TTL Metadata]
```

---

## Common Patterns Summary

| Pattern | Use Case | Complexity |
|---------|----------|------------|
| Simple GET | Fetch data | ⭐ Beginner |
| POST with body | Create resources | ⭐ Beginner |
| Multiple services | Call different APIs | ⭐⭐ Intermediate |
| Error handling | Production workflows | ⭐⭐ Intermediate |
| Scheduled sync | Data pipelines | ⭐⭐ Intermediate |
| Webhook pipeline | Event processing | ⭐⭐⭐ Advanced |
| Retry logic | Resilient workflows | ⭐⭐⭐ Advanced |

---

## Troubleshooting Examples

### Debug Workflow

Create a debug workflow to test your credential:

```
[Manual Trigger]
  → [HTTP Request: Test Endpoint]
  → [Function: Log Response]
  → [Set: Format Output]
```

**Log Function:**
```javascript
const response = $input.first().json;

console.log('Status:', response.statusCode);
console.log('Headers:', response.headers);
console.log('Body:', response.body);

return {
  success: response.statusCode === 200,
  timestamp: new Date().toISOString(),
  data: response
};
```

---

## More Resources

- [README.md](README.md) - Full documentation
- [QUICKSTART.md](QUICKSTART.md) - Get started quickly
- [VERSIONS.md](VERSIONS.md) - Compare credential versions
- [Google Cloud Run Docs](https://cloud.google.com/run/docs/authenticating/service-to-service)
- [Google Cloud Functions Docs](https://cloud.google.com/functions/docs/securing/authenticating)

---

## Contributing Examples

Have a useful example? We'd love to include it! Please submit a pull request with:

1. Clear scenario description
2. Complete n8n workflow configuration
3. Any required gcloud setup commands
4. Expected input/output examples

---

**Last Updated**: January 2025
**Version**: 1.0.0
