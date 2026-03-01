# Frontend CDK Stack Documentation

## Overview

This CDK stack deploys a production-ready React application using AWS S3 and CloudFront.

## Stack Name

`React-Landing-Page-Template-1772382836-Stack`

## Resources Created

### 1. S3 Bucket
- **Name:** `react-landing-page-template-1772382836`
- **Purpose:** Stores the built React application files
- **Configuration:**
  - Block public access (access via CloudFront only)
  - Server-side encryption (S3-managed)
  - Versioning enabled
  - Auto-delete on stack removal

### 2. CloudFront Distribution
- **Purpose:** Content delivery network for global distribution
- **Features:**
  - HTTPS redirect (HTTP → HTTPS)
  - Gzip and Brotli compression
  - Custom cache policy optimized for SPAs
  - Price class: 100 (North America & Europe)

### 3. Origin Access Identity (OAI)
- **Purpose:** Secure access from CloudFront to S3
- **Security:** S3 bucket is not publicly accessible

### 4. CloudFront Function
- **Name:** `react-landing-page-template-1772382836-url-rewrite`
- **Purpose:** URL rewriting for React Router (SPA routing)
- **Logic:**
  - Routes without file extensions → `/index.html`
  - Paths ending with `/` → append `index.html`
  - Enables client-side routing

### 5. Cache Policy
- **Name:** `react-landing-page-template-1772382836-cache-policy`
- **Configuration:**
  - Default TTL: 1 day
  - Min TTL: 0 seconds
  - Max TTL: 365 days
  - Compression: Gzip + Brotli enabled

### 6. Error Responses
- **403 Forbidden:** Redirect to `/index.html` (SPA routing)
- **404 Not Found:** Redirect to `/index.html` (SPA routing)
- **TTL:** 5 minutes

## Stack Outputs

The stack exports the following values:

1. **DistributionDomainName** - CloudFront domain (e.g., `d123abc.cloudfront.net`)
2. **CloudFrontURL** - Full HTTPS URL (e.g., `https://d123abc.cloudfront.net`)
3. **DistributionId** - CloudFront distribution ID (for invalidations)
4. **BucketName** - S3 bucket name
5. **BucketArn** - S3 bucket ARN

## Deployment Commands

```bash
# Set deployment ID
export DEPLOYMENT_ID="React-Landing-Page-Template-1772382836"

# Synthesize CloudFormation template
npm run build
npx cdk synth

# Deploy the stack
npx cdk deploy --require-approval never

# View outputs
npx cdk outputs

# Destroy the stack (cleanup)
npx cdk destroy
```

## Architecture

```
┌─────────────┐
│   Browser   │
└──────┬──────┘
       │ HTTPS
       ▼
┌─────────────────────────────┐
│  CloudFront Distribution    │
│  - SSL/TLS                  │
│  - Compression              │
│  - URL Rewrite Function     │
│  - Cache Policy             │
└──────┬──────────────────────┘
       │ Origin Access Identity
       ▼
┌─────────────────────────────┐
│     S3 Bucket               │
│  - Private                  │
│  - Versioned                │
│  - Encrypted                │
│  - React Build Files        │
└─────────────────────────────┘
```

## Security Features

✅ **Private S3 Bucket** - No public access  
✅ **HTTPS Only** - Redirects HTTP to HTTPS  
✅ **Origin Access Identity** - Secure CloudFront → S3 access  
✅ **Encryption at Rest** - S3 server-side encryption  
✅ **Encryption in Transit** - TLS 1.2+  
✅ **No Access Logging** - Disabled for cost optimization

## SPA Routing Support

The CloudFront Function handles React Router URLs:

- `/about` → Serves `/index.html` (React handles routing)
- `/users/123` → Serves `/index.html` (React handles routing)
- `/static/js/main.js` → Serves actual file
- `/` → Serves `/index.html`

## Cost Optimization

- **Price Class 100:** North America & Europe only (lowest cost)
- **No Logging:** CloudFront logging disabled
- **Efficient Caching:** Reduces S3 requests
- **Compression:** Reduces data transfer costs

## Monitoring

CloudFront metrics available in CloudWatch:
- Requests
- Bytes downloaded/uploaded
- Error rates (4xx, 5xx)
- Cache hit ratio

## Cleanup

To remove all resources:

```bash
npx cdk destroy
```

This will:
1. Delete CloudFront distribution (~10 min)
2. Empty and delete S3 bucket
3. Remove all CloudFormation resources

## Notes

- CloudFront deployment takes 10-15 minutes
- Cache invalidations may take 1-5 minutes
- Stack uses deployment ID for unique naming
- Compatible with parallel deployments
