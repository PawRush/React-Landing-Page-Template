# Frontend Stack Summary

## Stack Information
- **Stack Name**: `React-Landing-Page-Template-1772211286-Stack`
- **Deployment ID**: `React-Landing-Page-Template-1772211286`
- **Framework**: Create React App
- **Build Output**: `build/`

## AWS Resources Created

### S3 Bucket
- **Purpose**: Static website hosting
- **Name**: `react-landing-page-template-1772211286-website`
- **Features**:
  - Private bucket with no public access
  - S3 managed encryption
  - Auto-delete objects on stack deletion
  - SSL/TLS enforced

### CloudFront Distribution
- **Purpose**: Global content delivery with caching
- **Features**:
  - HTTPS redirect enforced
  - Gzip compression enabled
  - Optimized caching policy
  - Global edge locations (Price Class 100)
  - Custom error pages (403/404 → index.html for SPA routing)

### CloudFront Function
- **Name**: `React-Landing-Page-Template-1772211286-url-rewrite`
- **Purpose**: URL rewriting for SPA routing
- **Functionality**:
  - Routes requests without file extensions to `/index.html`
  - Handles directory requests (trailing slash)
  - Enables client-side routing for React Router

### Origin Access Control (OAC)
- **Name**: `React-Landing-Page-Template-1772211286-OAC`
- **Purpose**: Secure S3 access from CloudFront
- **Features**:
  - Uses modern SigV4 signing
  - Prevents direct S3 bucket access
  - CloudFront-only access policy

### Response Headers Policy
- **Name**: `React-Landing-Page-Template-1772211286-security-headers`
- **Security Headers**:
  - `X-Content-Type-Options: nosniff`
  - `X-Frame-Options: DENY`
  - `Referrer-Policy: strict-origin-when-cross-origin`
  - `Strict-Transport-Security: max-age=31536000; includeSubDomains`
  - `X-XSS-Protection: 1; mode=block`

### S3 Bucket Deployment
- **Purpose**: Automated deployment of build artifacts
- **Features**:
  - Automatic upload of build directory contents
  - CloudFront cache invalidation on deployment
  - Prune old files
  - 512 MiB memory for Lambda function

## Stack Outputs

The stack provides the following outputs:

1. **DistributionUrl**: CloudFront distribution HTTPS URL
2. **BucketName**: S3 bucket name
3. **DistributionId**: CloudFront distribution ID
4. **DeploymentId**: Unique deployment identifier
5. **BuildOutputPath**: Build directory path used

## Deployment Flow

1. Build React application → `build/` directory
2. CDK synthesizes CloudFormation template
3. CloudFormation creates S3 bucket
4. CloudFormation creates CloudFront distribution with OAC
5. S3 Bucket Deployment uploads build artifacts
6. CloudFront cache is invalidated
7. Application is live at CloudFront URL

## Security Features

✅ Private S3 bucket (no public access)
✅ HTTPS-only access via CloudFront
✅ Origin Access Control with SigV4 signing
✅ Comprehensive security headers
✅ SSL/TLS enforcement on S3 bucket
✅ S3 managed encryption at rest

## SPA Routing Support

The stack is configured for Single Page Application routing:

- CloudFront Function rewrites URLs without extensions to `/index.html`
- Custom error responses (403/404) return `/index.html` with 200 status
- Enables React Router and client-side navigation
- Direct URL access to any route works correctly

## Cost Optimization

- Price Class 100: North America and Europe only
- Optimized caching reduces origin requests
- Compressed content delivery
- Lambda@Edge avoided in favor of CloudFront Functions (cheaper)

## Tags

All resources are tagged with:
- `Project: React-Landing-Page-Template`
- `DeploymentId: React-Landing-Page-Template-1772211286`
- `Framework: Create-React-App`
- `ManagedBy: AWS-CDK`
