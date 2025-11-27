# Quick Start Guide

Get your Google Cloud Identity Token credential up and running in n8n in 3 simple steps.

## Prerequisites

- n8n installed and running
- A Google Cloud project
- A service account with appropriate permissions

## Step 1: Install the Credential (2 minutes)

### Option A: Automatic Installation

```bash
# Download and run the install script
./install.sh

# Or specify custom path
./install.sh /path/to/n8n/custom
```

### Option B: Manual Installation

```bash
# Create the directory
mkdir -p ~/.n8n/custom/credentials

# Copy the credential file
cp credentials/GoogleCloudIdentityToken.credentials.ts ~/.n8n/custom/credentials/

# Restart n8n
n8n restart  # or docker restart n8n
```

### Option C: Docker Installation

Add to your `docker-compose.yml`:

```yaml
services:
  n8n:
    volumes:
      - ./credentials:/home/node/.n8n/custom/credentials
```

Then restart:

```bash
docker-compose restart n8n
```

## Step 2: Create & Configure Credential (3 minutes)

### 2.1 Get Your Service Account JSON

If you don't have one:

```bash
# Set your project
gcloud config set project YOUR_PROJECT_ID

# Create service account
gcloud iam service-accounts create n8n-identity-token \
  --display-name="n8n Identity Token SA"

# Grant Cloud Run invoker role (if calling Cloud Run)
gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
  --member="serviceAccount:n8n-identity-token@YOUR_PROJECT_ID.iam.gserviceaccount.com" \
  --role="roles/run.invoker"

# Create and download key
gcloud iam service-accounts keys create n8n-sa-key.json \
  --iam-account=n8n-identity-token@YOUR_PROJECT_ID.iam.gserviceaccount.com
```

### 2.2 Configure in n8n

1. Open n8n interface
2. Go to **Settings** → **Credentials** → **Add Credential**
3. Search for **"Google Cloud Identity Token"**
4. Fill in:
   - **Name**: Give it a descriptive name (e.g., "Cloud Run Production")
   - **Service Account JSON**: Paste the entire content of your `n8n-sa-key.json` file
   - **Target Audience**: The URL of your protected service
     - For Cloud Run: `https://your-service-xyz.run.app`
     - For Cloud Functions: `https://region-project.cloudfunctions.net/function-name`
5. Click **Save**

### 2.3 Important: Target Audience

The Target Audience must match the service you're calling:

```
✅ Correct:
Target Audience: https://my-service-abc123.run.app
Request URL:     https://my-service-abc123.run.app/api/endpoint

❌ Wrong:
Target Audience: https://my-service-abc123.run.app/api
Request URL:     https://my-service-abc123.run.app/api/endpoint
```

Typically, use the base URL without any path.

## Step 3: Use in Workflow (1 minute)

### 3.1 Add HTTP Request Node

1. In your workflow, add an **HTTP Request** node
2. Configure:
   - **Method**: Choose your HTTP method (GET, POST, etc.)
   - **URL**: Your protected service URL
   - **Authentication**: Select **"Predefined Credential Type"**
   - **Credential Type**: Choose **"Google Cloud Identity Token"**
   - **Credential**: Select your configured credential

### 3.2 Test It

Click **"Execute Node"** to test. You should see a successful response from your protected service.

## Complete Example

Here's a complete workflow example:

```
[Manual Trigger] → [HTTP Request]
```

### HTTP Request Node Configuration:

```
Method: GET
URL: https://my-protected-service-abc123.run.app/api/users

Authentication:
  ├─ Type: Predefined Credential Type
  ├─ Credential Type: Google Cloud Identity Token
  └─ Credential: [Your configured credential]

Headers: (none needed - auth header is added automatically)
```

### Expected Behavior:

The credential will automatically:
1. Generate a signed JWT
2. Exchange it for an Identity Token
3. Add `Authorization: Bearer <token>` header
4. Your request is authenticated!

## Verification

### Test with gcloud CLI

Verify your setup works with gcloud:

```bash
# Get an identity token
TOKEN=$(gcloud auth print-identity-token \
  --audiences=https://your-service.run.app \
  --impersonate-service-account=your-sa@project.iam.gserviceaccount.com)

# Test the endpoint
curl -H "Authorization: Bearer $TOKEN" \
  https://your-service.run.app/api/test

# If this works, n8n should work too!
```

### Decode Token (Debugging)

```bash
# Install jq if needed: apt-get install jq

# Decode the token payload
echo $TOKEN | cut -d. -f2 | base64 -d | jq

# Check the claims:
# - aud should match your target audience
# - email should be your service account
# - exp should be in the future
```

## Troubleshooting

### Credential Not Showing Up

**Problem**: Can't find "Google Cloud Identity Token" in n8n credentials list.

**Solution**:
```bash
# Check if file exists
ls ~/.n8n/custom/credentials/GoogleCloudIdentityToken.credentials.ts

# Restart n8n
n8n restart  # or docker restart n8n

# Check n8n logs for loading errors
```

### 401 Unauthorized

**Problem**: Request returns 401 error.

**Solution**:
1. Verify service account has invoker role:
   ```bash
   gcloud run services get-iam-policy YOUR_SERVICE \
     --region=YOUR_REGION
   ```

2. Grant the role if missing:
   ```bash
   gcloud run services add-iam-policy-binding YOUR_SERVICE \
     --region=YOUR_REGION \
     --member="serviceAccount:your-sa@project.iam.gserviceaccount.com" \
     --role="roles/run.invoker"
   ```

### Invalid Audience

**Problem**: Error about audience mismatch.

**Solution**:
- Target Audience must match the service URL exactly
- Don't include paths or trailing slashes (usually)
- For Cloud Run, use: `https://service-name-hash.run.app`

### JSON Parse Error

**Problem**: Error parsing service account JSON.

**Solution**:
- Copy the entire JSON file content
- Ensure no extra characters or spaces
- Verify it's valid JSON: `cat key.json | jq`

## Next Steps

You're all set! Here's what you can do next:

1. **Read [EXAMPLES.md](EXAMPLES.md)** for real-world use cases
2. **Check [VERSIONS.md](VERSIONS.md)** to learn about the cached version
3. **Review [README.md](README.md)** for complete documentation
4. **Explore [PROJECT.md](PROJECT.md)** to understand the architecture

## Quick Reference Card

```
╔══════════════════════════════════════════════════════════╗
║  Google Cloud Identity Token - Quick Reference           ║
╠══════════════════════════════════════════════════════════╣
║                                                           ║
║  📁 File Location:                                       ║
║     ~/.n8n/custom/credentials/                           ║
║                                                           ║
║  🔑 Required Fields:                                     ║
║     • Service Account JSON (full content)                ║
║     • Target Audience (service URL)                      ║
║                                                           ║
║  🎯 Use Cases:                                           ║
║     • Cloud Run services                                 ║
║     • Cloud Functions                                    ║
║     • Custom authenticated backends                      ║
║                                                           ║
║  ⚙️  IAM Role Needed:                                    ║
║     • roles/run.invoker (Cloud Run)                      ║
║     • roles/cloudfunctions.invoker (Functions)           ║
║                                                           ║
║  ⏱️  Token Lifetime:                                     ║
║     • 1 hour (auto-generated on each request)            ║
║                                                           ║
║  🐛 Debug Command:                                       ║
║     gcloud auth print-identity-token \                   ║
║       --audiences=https://your-service.run.app \         ║
║       --impersonate-service-account=sa@project.iam...    ║
║                                                           ║
╚══════════════════════════════════════════════════════════╝
```

## Common Commands

```bash
# Create service account
gcloud iam service-accounts create SA_NAME

# Grant invoker role
gcloud run services add-iam-policy-binding SERVICE \
  --member="serviceAccount:SA@PROJECT.iam.gserviceaccount.com" \
  --role="roles/run.invoker"

# Create key
gcloud iam service-accounts keys create key.json \
  --iam-account=SA@PROJECT.iam.gserviceaccount.com

# Test token generation
gcloud auth print-identity-token \
  --audiences=https://service.run.app \
  --impersonate-service-account=SA@PROJECT.iam.gserviceaccount.com

# Test API call
curl -H "Authorization: Bearer $(gcloud auth print-identity-token ...)" \
  https://service.run.app/api/endpoint
```

## Support

Need help? Check these resources:

- [Full README](README.md) - Complete documentation
- [Examples](EXAMPLES.md) - Real-world use cases
- [Troubleshooting](README.md#troubleshooting) - Common issues
- [Google Cloud Docs](https://cloud.google.com/docs/authentication/get-id-token)

---

**Time to complete**: ~6 minutes total
**Difficulty**: Beginner-friendly
**Prerequisites**: n8n + Google Cloud project
