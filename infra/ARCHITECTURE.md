# Architecture Diagram

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                          End Users                                   │
└────────────────────────────┬────────────────────────────────────────┘
                             │ HTTPS
                             ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    CloudFront Distribution                           │
│  ┌───────────────────────────────────────────────────────────────┐  │
│  │  • Global CDN with edge caching                               │  │
│  │  • HTTPS redirect enforced                                    │  │
│  │  • Gzip compression                                           │  │
│  │  • Custom domain support (optional)                           │  │
│  └───────────────────────────────────────────────────────────────┘  │
│                                                                       │
│  ┌───────────────────────────────────────────────────────────────┐  │
│  │  CloudFront Function (Viewer Request)                         │  │
│  │  • URL rewriting for SPA routing                              │  │
│  │  • /about → /index.html                                       │  │
│  │  • /contact/ → /contact/index.html                            │  │
│  └───────────────────────────────────────────────────────────────┘  │
│                                                                       │
│  ┌───────────────────────────────────────────────────────────────┐  │
│  │  Response Headers Policy                                      │  │
│  │  • HSTS                                                        │  │
│  │  • X-Frame-Options                                            │  │
│  │  • X-Content-Type-Options                                     │  │
│  │  • XSS Protection                                             │  │
│  └───────────────────────────────────────────────────────────────┘  │
└────────────────────────────┬────────────────────────────────────────┘
                             │ Origin Access Control (OAC)
                             │ SigV4 signed requests
                             ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      S3 Bucket (Private)                             │
│  ┌───────────────────────────────────────────────────────────────┐  │
│  │  • Bucket: react-landing-page-template-1772211286-website    │  │
│  │  • Block all public access                                    │  │
│  │  • S3 managed encryption                                      │  │
│  │  • SSL/TLS enforced                                           │  │
│  │  • Auto-delete on stack removal                               │  │
│  └───────────────────────────────────────────────────────────────┘  │
│                                                                       │
│  Static Files:                                                        │
│  ├── index.html                                                       │
│  ├── static/                                                          │
│  │   ├── css/                                                         │
│  │   ├── js/                                                          │
│  │   └── media/                                                       │
│  └── [other assets]                                                   │
└─────────────────────────────────────────────────────────────────────┘
```

## Request Flow

### Successful Request for Root
```
User Request: https://d1234567890.cloudfront.net/
     │
     ▼
CloudFront receives request
     │
     ▼
CloudFront Function executes
     │ (no rewrite needed for root)
     ▼
Check CloudFront cache
     │
     ├─ Cache HIT → Return cached content
     │
     └─ Cache MISS
           │
           ▼
     Request to S3 via OAC
           │
           ▼
     S3 returns index.html
           │
           ▼
     CloudFront caches response
           │
           ▼
     Add security headers
           │
           ▼
     Return to user
```

### SPA Route Request
```
User Request: https://d1234567890.cloudfront.net/about
     │
     ▼
CloudFront receives request
     │
     ▼
CloudFront Function executes
     │ (URI has no extension)
     ▼
Rewrite: /about → /index.html
     │
     ▼
Check CloudFront cache for /index.html
     │
     ├─ Cache HIT → Return cached index.html
     │
     └─ Cache MISS
           │
           ▼
     Request to S3: /index.html
           │
           ▼
     S3 returns index.html
           │
           ▼
     CloudFront caches response
           │
           ▼
     Add security headers
           │
           ▼
     Return to user
           │
           ▼
React Router handles /about route client-side
```

### Static Asset Request
```
User Request: https://d1234567890.cloudfront.net/static/css/main.abc123.css
     │
     ▼
CloudFront receives request
     │
     ▼
CloudFront Function executes
     │ (URI has extension, no rewrite)
     ▼
Check CloudFront cache
     │
     ├─ Cache HIT → Return cached CSS
     │
     └─ Cache MISS
           │
           ▼
     Request to S3 via OAC
           │
           ▼
     S3 returns CSS file
           │
           ▼
     CloudFront caches (long TTL)
           │
           ▼
     Compress with Gzip
           │
           ▼
     Add security headers
           │
           ▼
     Return to user
```

## Deployment Flow

```
Developer's Machine                CDK / CloudFormation              AWS Resources
─────────────────                 ──────────────────────            ──────────────

   yarn build
       │
       ▼
   build/ directory
   created with
   React app
       │
       ▼
   cdk deploy
       │
       ▼
                               Synthesize CloudFormation
                               template from CDK code
                                       │
                                       ▼
                               Upload template to S3
                                       │
                                       ▼
                               CloudFormation creates:
                                       │
                                       ├─────────────────────┐
                                       │                     │
                                       ▼                     ▼
                                   S3 Bucket           CloudFront
                                   Created             Distribution
                                       │               Created
                                       │                     │
                                       └──────┬──────────────┘
                                              │
                                              ▼
                                       OAC Created &
                                       Linked
                                              │
                                              ▼
                                       CloudFront Function
                                       Created
                                              │
                                              ▼
                                       Security Headers
                                       Policy Created
                                              │
                                              ▼
                                       S3 Bucket Policy
                                       Applied
                                              │
                                              ▼
                               BucketDeployment Custom Resource
                               Triggers Lambda
                                       │
                                       ▼
                               Lambda uploads build/ 
                               contents to S3
                                       │
                                       ▼
                               Lambda invalidates
                               CloudFront cache
                                       │
                                       ▼
                               Stack creation complete
                                       │
                                       ▼
   CloudFront URL output
   Application is live!
```

## Security Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        Security Layers                           │
└─────────────────────────────────────────────────────────────────┘

Layer 1: Transport Security
├─ HTTPS only (HTTP → HTTPS redirect)
├─ TLS 1.2+ enforced
└─ Certificate managed by CloudFront

Layer 2: Access Control
├─ S3 bucket: Block all public access
├─ Origin Access Control (OAC) with SigV4
├─ CloudFront-only access to S3
└─ IAM policies for deployment

Layer 3: Content Security
├─ X-Content-Type-Options: nosniff
├─ X-Frame-Options: DENY
├─ X-XSS-Protection: 1; mode=block
├─ Referrer-Policy: strict-origin-when-cross-origin
└─ Strict-Transport-Security: max-age=31536000

Layer 4: Data Protection
├─ S3 encryption at rest (SSE-S3)
├─ SSL/TLS in transit enforced
└─ Versioning disabled (cost optimization)

Layer 5: Application Security
├─ CloudFront compression (reduces attack surface)
├─ Error page redirection (prevents info disclosure)
└─ React app security best practices
```

## CDK Resource Dependencies

```
FrontendStack
    │
    ├─ WebsiteBucket (S3::Bucket)
    │       │
    │       └─ BucketPolicy (depends on Distribution for ARN)
    │
    ├─ WebsiteOAC (CloudFront::OriginAccessControl)
    │
    ├─ UrlRewriteFunction (CloudFront::Function)
    │
    ├─ SecurityHeadersPolicy (CloudFront::ResponseHeadersPolicy)
    │
    ├─ Distribution (CloudFront::Distribution)
    │       │
    │       ├─ depends on: WebsiteBucket
    │       ├─ depends on: WebsiteOAC
    │       ├─ depends on: UrlRewriteFunction
    │       └─ depends on: SecurityHeadersPolicy
    │
    └─ DeployWebsite (Custom::BucketDeployment)
            │
            ├─ depends on: WebsiteBucket
            └─ depends on: Distribution (for cache invalidation)
```

## Scaling & Performance

- **Global Edge Locations**: Content cached in 90+ edge locations
- **Cache Hit Ratio**: Optimized policies for high cache hit rates
- **Compression**: Gzip for text-based assets (70%+ size reduction)
- **Origin Shield**: Optional (not enabled by default)
- **Auto-scaling**: S3 and CloudFront scale automatically

## Cost Structure

```
Component               Cost Model                  Optimization
─────────────────────  ──────────────────────────  ───────────────────────
S3 Storage             $0.023/GB                   Minimal (static files)
S3 Requests            $0.0004/1K requests         Cached by CloudFront
CloudFront Transfer    $0.085/GB (North America)   Price Class 100 only
CloudFront Requests    $0.0075/10K requests        Efficient caching
CloudFront Functions   $0.10/1M invocations        Cheaper than Lambda@Edge
CloudFormation         Free                         -
```

## Monitoring & Observability

Available CloudWatch metrics:
- CloudFront: Requests, Bytes, Error rates, Cache hit ratio
- S3: Bucket size, Request count
- CloudFront Function: Invocation count, Errors
- Custom: Application-level metrics (if configured)

## Disaster Recovery

- **RTO (Recovery Time Objective)**: ~30 minutes
- **RPO (Recovery Point Objective)**: Last deployment
- **Backup**: Source code in Git, CloudFormation template
- **Recovery**: Redeploy stack from source

```
Disaster Scenario          Recovery Steps
─────────────────────     ──────────────────────────────────
Stack deleted              cdk deploy (recreates everything)
S3 bucket corrupted        Redeploy (autoDeleteObjects: true)
CloudFront misconfigured   cdk deploy (updates distribution)
Region failure             Deploy to different region
```
