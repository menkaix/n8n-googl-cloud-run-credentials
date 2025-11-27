# Version Comparison

This package provides two versions of the Google Cloud Identity Token credential. This document helps you choose the right one for your use case.

## Quick Comparison

| Feature | Standard Version | Cached Version (v2) |
|---------|------------------|---------------------|
| **File** | `GoogleCloudIdentityToken.credentials.ts` | `GoogleCloudIdentityToken.credentials.v2.ts` |
| **Credential Name** | `googleCloudIdentityTokenApi` | `googleCloudIdentityTokenApiV2` |
| **Token Caching** | ❌ No | ✅ Yes (50 minutes) |
| **API Calls** | One per request | One per ~50 minutes |
| **Configuration** | 2 fields | 3 fields (+ cache toggle) |
| **Memory Usage** | Minimal | Slight increase |
| **Best For** | Testing, low-volume | Production, high-volume |
| **Complexity** | Simple | Slightly complex |

## Standard Version

### Overview

The standard version generates a fresh identity token for every HTTP request made by n8n.

### File Location
```
credentials/GoogleCloudIdentityToken.credentials.ts
```

### Configuration Fields

1. **Service Account JSON** (required)
   - The full JSON key file content

2. **Target Audience** (required)
   - The service URL (e.g., `https://service.run.app`)

### How It Works

```
┌─────────────┐
│   Request   │
└──────┬──────┘
       │
       ▼
┌─────────────────────────┐
│  Generate JWT           │
│  Sign with private key  │
└──────┬──────────────────┘
       │
       ▼
┌─────────────────────────┐
│  Exchange for ID token  │
│  (Call Google OAuth)    │
└──────┬──────────────────┘
       │
       ▼
┌─────────────────────────┐
│  Add to Auth header     │
│  Make HTTP request      │
└─────────────────────────┘
```

### Pros

✅ **Simple**: No caching logic, easy to understand
✅ **Always fresh**: Every token is newly generated
✅ **No memory overhead**: No cache storage needed
✅ **Stateless**: Each request is independent
✅ **Best for testing**: Eliminates cache-related issues

### Cons

❌ **More API calls**: Calls Google OAuth for every request
❌ **Slower**: Each request has additional latency
❌ **Rate limits**: Higher risk of hitting OAuth API limits
❌ **Cost**: More API usage (though minimal)

### When to Use

- 🧪 **Development and testing**
- 📊 **Low-volume workflows** (< 10 requests per hour)
- 🔍 **Debugging** identity token issues
- 🎓 **Learning** how the authentication works
- ⚡ **Quick prototypes**

### Example Metrics

```
Workflow: 5 HTTP requests per execution
Executions: 10 per hour
Google OAuth calls: 50 per hour
Token generation time: ~200-500ms per request
```

## Cached Version (v2)

### Overview

The cached version stores generated tokens in memory and reuses them for up to 50 minutes.

### File Location
```
credentials/GoogleCloudIdentityToken.credentials.v2.ts
```

### Configuration Fields

1. **Service Account JSON** (required)
   - The full JSON key file content

2. **Target Audience** (required)
   - The service URL

3. **Enable Token Cache** (optional, default: true)
   - Toggle caching on/off

### How It Works

```
┌─────────────┐
│   Request   │
└──────┬──────┘
       │
       ▼
   ┌────────────┐
   │ Check      │  ← Cache Key: "email:audience"
   │ Cache      │
   └─────┬──────┘
         │
    ┌────┴────┐
    │         │
 Found?    Not Found
    │         │
    │         ▼
    │    ┌──────────────┐
    │    │ Generate new │
    │    │ token        │
    │    └──────┬───────┘
    │           │
    │           ▼
    │    ┌──────────────┐
    │    │ Store in     │
    │    │ cache        │
    │    │ (50 min TTL) │
    │    └──────┬───────┘
    │           │
    └───────────┘
         │
         ▼
   ┌──────────────┐
   │ Use token    │
   │ in request   │
   └──────────────┘
```

### Caching Details

**Cache Key Format:**
```
{service_account_email}:{target_audience}
```

**Example:**
```
n8n-sa@my-project.iam.gserviceaccount.com:https://service.run.app
```

**Cache Duration:**
- Token validity: 1 hour (from Google)
- Cache duration: 50 minutes (safety margin)
- Refresh threshold: 5 minutes before expiry

**Cache Storage:**
- Stored in: In-memory JavaScript Map
- Cleared when: n8n restarts
- Shared across: All workflows using the same credential

### Pros

✅ **Faster**: Reuses tokens, no OAuth call needed
✅ **Fewer API calls**: ~1 call per hour instead of per request
✅ **Better performance**: Reduced latency
✅ **Rate limit safe**: Minimal OAuth API usage
✅ **Production-ready**: Optimized for high-volume
✅ **Configurable**: Can disable cache per credential

### Cons

❌ **Memory usage**: Stores tokens in memory
❌ **Cache invalidation**: Tokens persist until expiry
❌ **Slightly complex**: More code to maintain
❌ **Stateful**: Cache tied to n8n process
❌ **Debugging**: Cache can mask some issues

### When to Use

- 🚀 **Production workflows**
- 📈 **High-volume** (> 20 requests per hour)
- ⏱️ **Performance-critical** applications
- 💰 **Cost optimization**
- 🔄 **Frequent API calls** to the same service
- ⚡ **Low-latency requirements**

### Example Metrics

```
Workflow: 5 HTTP requests per execution
Executions: 100 per hour
Total requests: 500 per hour
Google OAuth calls: ~10 per hour (cache hits: 98%)
Token generation time: ~5ms (cache hit), ~300ms (cache miss)
```

## Performance Comparison

### Latency

| Scenario | Standard | Cached |
|----------|----------|---------|
| First request | 300-500ms | 300-500ms |
| Subsequent requests | 300-500ms | 5-10ms |
| 100 requests | 30-50 seconds | 500ms + 30s = 30.5s |

### API Calls to Google OAuth

| Usage Pattern | Standard | Cached |
|---------------|----------|---------|
| 10 req/hour | 10 calls | ~1 call |
| 100 req/hour | 100 calls | ~2 calls |
| 1000 req/hour | 1000 calls | ~20 calls |

### Memory Usage

| Version | Per Credential | Per Token Cached |
|---------|----------------|------------------|
| Standard | ~1 KB | 0 |
| Cached | ~1 KB | ~2 KB |

*Note: Memory impact is negligible for most use cases*

## Migration Guide

### From Standard to Cached

1. **Copy the v2 file:**
   ```bash
   cp credentials/GoogleCloudIdentityToken.credentials.v2.ts \
      ~/.n8n/custom/credentials/
   ```

2. **Restart n8n:**
   ```bash
   n8n restart
   ```

3. **Update workflows:**
   - Go to each workflow using the standard credential
   - Change credential type to "Google Cloud Identity Token (Cached)"
   - Re-select your credential or create a new one
   - Test the workflow

4. **Monitor performance:**
   - Check workflow execution times
   - Verify no authentication errors

### From Cached to Standard

1. **Update workflows:**
   - Change credential type to "Google Cloud Identity Token"
   - Re-select or create credential

2. **Optional - Remove v2 file:**
   ```bash
   rm ~/.n8n/custom/credentials/GoogleCloudIdentityToken.credentials.v2.ts
   ```

3. **Restart n8n**

## Decision Matrix

Use this flowchart to choose the right version:

```
                   Start
                     │
                     ▼
              ┌─────────────┐
              │ Production  │  No
              │   use?      ├────────┐
              └─────┬───────┘        │
                    │ Yes            │
                    ▼                │
              ┌─────────────┐        │
              │  > 20 req   │  No    │
              │  per hour?  ├────────┤
              └─────┬───────┘        │
                    │ Yes            │
                    ▼                │
              ┌─────────────┐        │
              │ Performance │  No    │
              │  critical?  ├────────┤
              └─────┬───────┘        │
                    │ Yes            │
                    ▼                │
              ┌─────────────┐        │
              │  Use V2     │        │
              │  (Cached)   │        │
              └─────────────┘        │
                                     │
                    ┌────────────────┘
                    │
                    ▼
              ┌─────────────┐
              │  Use V1     │
              │ (Standard)  │
              └─────────────┘
```

## Recommendations by Use Case

### Development
- **Recommended**: Standard
- **Reason**: Simpler debugging, no cache interference

### Testing
- **Recommended**: Standard
- **Reason**: Fresh tokens, predictable behavior

### Low-Volume Production
- **Recommended**: Standard
- **Reason**: Simplicity, no real performance difference

### High-Volume Production
- **Recommended**: Cached (v2)
- **Reason**: Performance, cost optimization

### Mixed Workloads
- **Recommended**: Both
- **Reason**: Use standard for low-volume, cached for high-volume

### Debugging Issues
- **Recommended**: Standard
- **Reason**: Eliminates caching as a variable

## Coexistence

Both versions can coexist in the same n8n installation:

```bash
~/.n8n/custom/credentials/
├── GoogleCloudIdentityToken.credentials.ts      # Standard
└── GoogleCloudIdentityToken.credentials.v2.ts   # Cached
```

They will appear as separate credential types in n8n:
- "Google Cloud Identity Token"
- "Google Cloud Identity Token (Cached)"

You can use both in different workflows based on your needs.

## Cache Control (v2 only)

### Disable Cache for Specific Credential

When creating/editing a credential, toggle "Enable Token Cache" to `false`:

```
✅ Enable Token Cache → Caching on
❌ Enable Token Cache → Caching off (behaves like standard)
```

### Clear Cache

Cache is automatically cleared when:
- n8n restarts
- Token expires (after 50 minutes)

To manually clear:
```bash
# Restart n8n
n8n restart

# Or
docker restart n8n-container
```

### Monitor Cache Usage

The cached version doesn't expose metrics, but you can estimate:

```
Cache Hit Rate = (Total Requests - OAuth Calls) / Total Requests

Example:
Total Requests: 500
OAuth Calls: 10
Cache Hit Rate: (500 - 10) / 500 = 98%
```

## Security Implications

### Standard Version
- ✅ Token lifetime: max 1 hour per request
- ✅ Fresh token = minimal window if key compromised
- ❌ More OAuth traffic = more audit logs

### Cached Version
- ✅ Fewer OAuth calls = less attack surface
- ❌ Token lives for ~50 minutes in memory
- ❌ Memory dump could expose cached tokens
- ✅ Still complies with token expiry

**Verdict**: Both are secure. Cached adds minimal risk.

## Cost Analysis

### Google OAuth API
- **Pricing**: Free (no direct cost)
- **Quota**: 10,000 requests per 100 seconds
- **Impact**:
  - Standard: Higher usage but still within quota
  - Cached: Negligible usage

### n8n Performance
- **Execution time**:
  - Standard: +300ms per request
  - Cached: +5ms per request (cache hit)

### Infrastructure
- **Compute**:
  - Standard: Slightly higher CPU per request
  - Cached: Minimal difference

**Verdict**: Cached is more efficient but cost difference is negligible for most users.

## FAQ

**Q: Can I switch versions without breaking workflows?**
A: Yes, but you'll need to update the credential type in each workflow and restart n8n.

**Q: Does cached version work with multiple n8n instances?**
A: Each instance has its own cache. Not shared across instances.

**Q: What happens if n8n crashes during cache?**
A: Cache is lost. Next request will generate a fresh token.

**Q: Can I set a custom cache duration?**
A: Not currently. It's hardcoded to 50 minutes for safety.

**Q: Does cache persist to disk?**
A: No, it's in-memory only and cleared on restart.

**Q: Can I use both versions for the same service?**
A: Yes, but there's no benefit. Pick one per use case.

## Summary

| Choose Standard If... | Choose Cached If... |
|-----------------------|---------------------|
| Testing/development | Production use |
| Low volume (< 20 req/hr) | High volume (> 20 req/hr) |
| Debugging issues | Performance matters |
| Learning the system | Cost optimization |
| Simplicity preferred | Efficiency preferred |

---

**Need help choosing?** See [README.md](README.md) or [QUICKSTART.md](QUICKSTART.md) for more guidance.

---

**Last Updated**: January 2025
**Versions Documented**: v1.0.0 (both standard and cached)
