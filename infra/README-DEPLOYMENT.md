# CDK Frontend Deployment Stack

## Overview

This CDK stack deploys a React Single Page Application (SPA) to AWS using:
- **S3** for static file hosting
- **CloudFront** for global CDN distribution
- **Origin Access Control (OAC)** for secure S3 access
- **CloudFront Functions** for SPA routing

## Stack Configuration

### Deployment ID
**React-Landing-Page-Template-1772189649**

All AWS resources are named using this deployment ID to avoid conflicts with parallel deployments.

### AWS Resources Created

| Resource | Name/ID | Purpose |
|----------|---------|---------|
| CloudFormation Stack | `React-Landing-Page-Template-1772189649-stack` | Infrastructure stack |
| S3 Bucket | `react-landing-page-template-1772189649-bucket` | Static file storage |
| CloudFront Distribution | Auto-generated | Global CDN |
| CloudFront Function | `React-Landing-Page-Template-1772189649-url-rewrite` | SPA routing |
| Origin Access Control | `React-Landing-Page-Template-1772189649-OAC` | Secure S3 access |

## Features

### 1. SPA Routing Support
- CloudFront Function rewrites URLs without file extensions to `/index.html`
- Error responses (403/404) redirect to `/index.html` with 200 status
- Supports client-side routing in React Router

### 2. Security
- S3 bucket is NOT publicly accessible
- CloudFront accesses S3 via Origin Access Control (OAC)
- HTTPS enforced (HTTP redirects to HTTPS)
- TLS 1.2+ minimum protocol version

### 3. Performance Optimization
- CloudFront caching with optimized cache policy
- Gzip/Brotli compression enabled
- Static assets cached for 365 days (immutable)
- Automatic cache invalidation on deployment

### 4. Cost Optimization
- Price Class 100 (North America & Europe only)
- S3 lifecycle policies (if configured)
- CloudFront caching reduces S3 requests

## Deployment Commands

### Prerequisites
```bash
# Ensure you're in the infra directory
cd infra

# Install dependencies (if not already done)
npm install
```

### Build Application
```bash
# Build the React application from repository root
cd ..
yarn build
```

### Deploy Stack
```bash
# From infra directory
cd infra

# Synthesize CloudFormation template (preview)
npx cdk synth

# Deploy to AWS
npx cdk deploy

# Deploy with auto-approval (no confirmation prompt)
npx cdk deploy --require-approval never
```

### View Outputs
```bash
# After deployment, view outputs
npx cdk deploy --outputs-file outputs.json
```

### Destroy Stack
```bash
# Remove all resources
npx cdk destroy
```

## Stack Outputs

After deployment, the following values are exported:

| Output | Description | Export Name |
|--------|-------------|-------------|
| DistributionDomainName | CloudFront domain (e.g., d111111abcdef8.cloudfront.net) | `{deploymentId}-DistributionDomainName` |
| DistributionId | CloudFront distribution ID | `{deploymentId}-DistributionId` |
| BucketName | S3 bucket name | `{deploymentId}-BucketName` |
| WebsiteURL | Full HTTPS URL to access the application | `{deploymentId}-WebsiteURL` |

## SPA Routing Logic

The CloudFront Function implements the following logic:

```javascript
function handler(event) {
    var request = event.request;
    var uri = request.uri;
    
    // Check if the URI is missing a file extension
    if (!uri.includes('.')) {
        request.uri = '/index.html';
    }
    
    // If URI ends with '/', append index.html
    if (uri.endsWith('/')) {
        request.uri += 'index.html';
    }
    
    return request;
}
```

This ensures:
- `/` → `/index.html`
- `/about` → `/index.html` (React Router handles client-side)
- `/styles.css` → `/styles.css` (static assets pass through)
- `/static/js/main.abc123.js` → `/static/js/main.abc123.js` (hashed files)

## Cache Strategy

### HTML Files
- Max-Age: 0 (via error response configuration)
- Always fetch fresh version to get latest app shell

### Static Assets (JS, CSS, Images)
- Max-Age: 365 days
- Immutable (because Create React App uses content hashing)
- Automatic cache invalidation on new deployment

### CloudFront Cache Behaviors
- Policy: `CACHING_OPTIMIZED` (AWS managed)
- Compression: Enabled (Gzip/Brotli)
- Allowed Methods: GET, HEAD, OPTIONS
- Cached Methods: GET, HEAD, OPTIONS

## Environment Variables

The stack can be configured via:

1. **CDK Context** (cdk.json):
   ```json
   {
     "deploymentId": "React-Landing-Page-Template-1772189649"
   }
   ```

2. **Environment Variable**:
   ```bash
   export DEPLOYMENT_ID="React-Landing-Page-Template-1772189649"
   npx cdk deploy
   ```

3. **Command-line Context**:
   ```bash
   npx cdk deploy -c deploymentId=React-Landing-Page-Template-1772189649
   ```

## Troubleshooting

### Build Path Not Found
If deployment fails with "build path not found":
```bash
# Ensure React app is built first
cd ..
yarn build
cd infra
npx cdk deploy
```

### Stack Already Exists
If you get "stack already exists" error:
```bash
# Update existing stack
npx cdk deploy

# Or destroy and recreate
npx cdk destroy
npx cdk deploy
```

### CloudFront Propagation
CloudFront distributions take 10-15 minutes to fully propagate globally. The stack will show as complete, but distribution may still be deploying.

### Cache Issues
If you see old content after deployment:
```bash
# Manual cache invalidation
aws cloudfront create-invalidation \
  --distribution-id YOUR_DISTRIBUTION_ID \
  --paths "/*"
```

Note: BucketDeployment construct automatically invalidates cache, so this is rarely needed.

## Monitoring

### CloudWatch Logs
- CloudFront access logs (if enabled)
- Lambda@Edge logs (not used in this stack)
- CloudFront Function logs (limited)

### Metrics
Monitor in CloudWatch:
- CloudFront requests
- Error rates (4xx, 5xx)
- Cache hit ratio
- Origin latency

## Cost Estimation

Approximate monthly costs (based on moderate traffic):
- S3 storage: ~$0.50 (for 20GB)
- S3 requests: ~$0.40 (for 100K requests)
- CloudFront data transfer: ~$8.50 (for 100GB)
- CloudFront requests: ~$1.00 (for 1M requests)

**Total: ~$10.40/month** for moderate usage

Free Tier benefits:
- CloudFront: 1TB data transfer + 10M requests/month (first 12 months)
- S3: 5GB storage + 20K GET requests/month (first 12 months)

## Security Best Practices

✅ Implemented:
- S3 bucket not publicly accessible
- CloudFront OAC for S3 access
- HTTPS enforced
- Block all public access on S3
- IAM policies with least privilege

🔧 Optional Enhancements:
- Custom domain with ACM certificate
- WAF rules for DDoS protection
- Security headers (CSP, HSTS, etc.)
- CloudFront geo-restrictions

## Next Steps

After deployment:
1. Test the CloudFront URL
2. Verify all routes work correctly
3. Check browser console for errors
4. Test on multiple devices/browsers
5. Consider setting up custom domain
6. Set up monitoring alerts
7. Document the CloudFront URL for team

## Support

For issues or questions:
- CDK Documentation: https://docs.aws.amazon.com/cdk/
- CloudFront Documentation: https://docs.aws.amazon.com/cloudfront/
- AWS Support: https://console.aws.amazon.com/support/
