# Deployment Documentation

## 🚀 Deployment Status: LIVE

**Deployment Date:** March 1, 2026  
**Deployment ID:** React-Landing-Page-Template-1772382836  
**Status:** ✅ Successfully Deployed

---

## 🌐 Live Application

### **Application URL**
**🔗 https://d2v0vx81hk5vb7.cloudfront.net**

The application is live and accessible worldwide via CloudFront CDN.

---

## 📦 AWS Resources

### CloudFormation Stack
- **Stack Name:** `React-Landing-Page-Template-1772382836-Stack`
- **Status:** CREATE_COMPLETE
- **Region:** us-east-1

### S3 Bucket
- **Bucket Name:** `react-landing-page-template-1772382836`
- **Bucket ARN:** `arn:aws:s3:::react-landing-page-template-1772382836`
- **Files:** 92 files (2.9 MB)
- **Encryption:** AES256
- **Public Access:** Blocked (CloudFront OAI only)

### CloudFront Distribution
- **Distribution ID:** `E3EMVAQT1LTAMX`
- **Domain Name:** `d2v0vx81hk5vb7.cloudfront.net`
- **Status:** Deployed
- **HTTP Version:** HTTP/2
- **IPv6:** Enabled
- **Price Class:** PriceClass_100 (US, Canada, Europe)

---

## 📊 Stack Outputs

```json
{
  "React-Landing-Page-Template-1772382836-Stack": {
    "BucketArn": "arn:aws:s3:::react-landing-page-template-1772382836",
    "CloudFrontURL": "https://d2v0vx81hk5vb7.cloudfront.net",
    "BucketName": "react-landing-page-template-1772382836",
    "DistributionId": "E3EMVAQT1LTAMX",
    "DistributionDomainName": "d2v0vx81hk5vb7.cloudfront.net"
  }
}
```

---

## ⚡ Quick Commands

### View Stack Details
```bash
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1772382836-Stack \
  --query 'Stacks[0].[StackStatus,CreationTime,LastUpdatedTime]' \
  --output table
```

### View Stack Outputs
```bash
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1772382836-Stack \
  --query 'Stacks[0].Outputs' \
  --output table
```

### List S3 Bucket Contents
```bash
aws s3 ls s3://react-landing-page-template-1772382836/ --recursive --summarize
```

### View CloudFront Distribution
```bash
aws cloudfront get-distribution --id E3EMVAQT1LTAMX \
  --query 'Distribution.{Status:Status,DomainName:DomainName,Enabled:DistributionConfig.Enabled}' \
  --output table
```

### Test Application
```bash
# Test HTTPS endpoint
curl -I https://d2v0vx81hk5vb7.cloudfront.net

# Test with detailed timing
curl -w "\nStatus: %{http_code}\nTime: %{time_total}s\n" \
  -o /dev/null -s https://d2v0vx81hk5vb7.cloudfront.net
```

---

## 🔄 Update Deployment

### Update Application Code

```bash
# 1. Make changes to your React application

# 2. Build the application
npm run build

# 3. Upload to S3
aws s3 sync build/ s3://react-landing-page-template-1772382836/ \
  --delete \
  --cache-control "public,max-age=31536000,immutable" \
  --exclude "*.html" \
  --exclude "robots.txt"

aws s3 sync build/ s3://react-landing-page-template-1772382836/ \
  --cache-control "no-cache" \
  --exclude "*" \
  --include "*.html" \
  --include "robots.txt"

# 4. Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id E3EMVAQT1LTAMX \
  --paths "/*"
```

### Using the Deployment Script

```bash
# Run the complete deployment script
./scripts/deploy.sh
```

This script will:
- ✅ Validate prerequisites
- ✅ Install dependencies
- ✅ Build the React application
- ✅ Deploy CDK infrastructure
- ✅ Upload files to S3
- ✅ Invalidate CloudFront cache

---

## 🔍 Monitoring

### View Stack Events
```bash
aws cloudformation describe-stack-events \
  --stack-name React-Landing-Page-Template-1772382836-Stack \
  --max-items 20 \
  --query 'StackEvents[*].[Timestamp,ResourceStatus,ResourceType,LogicalResourceId]' \
  --output table
```

### Check Distribution Status
```bash
aws cloudfront get-distribution --id E3EMVAQT1LTAMX \
  --query 'Distribution.Status' \
  --output text
```

### View S3 Bucket Size
```bash
aws s3 ls s3://react-landing-page-template-1772382836/ --recursive --summarize | tail -2
```

### Check Application Health
```bash
# Simple health check
curl -f https://d2v0vx81hk5vb7.cloudfront.net && echo "✅ Application is healthy"

# Detailed check
curl -v https://d2v0vx81hk5vb7.cloudfront.net 2>&1 | grep -E "HTTP/|< [Cc]ontent-|< [Xx]-"
```

---

## 🔒 Security Features

### S3 Bucket Security
- ✅ Server-side encryption (AES256)
- ✅ Public access blocked (all 4 settings)
- ✅ CloudFront Origin Access Identity (OAI) only
- ✅ Bucket policy restricts direct access
- ✅ No public ACLs

### CloudFront Security
- ✅ HTTPS enforced (HTTP redirects to HTTPS)
- ✅ Modern TLS protocols
- ✅ HTTP/2 enabled
- ✅ Origin Access Identity configured
- ✅ Secure headers

### Verify Security Settings

```bash
# Check S3 encryption
aws s3api get-bucket-encryption \
  --bucket react-landing-page-template-1772382836

# Check public access block
aws s3api get-public-access-block \
  --bucket react-landing-page-template-1772382836

# Test HTTPS enforcement
curl -I http://d2v0vx81hk5vb7.cloudfront.net
# Should return: 301 Moved Permanently → HTTPS
```

---

## 🚀 Performance

### Caching Strategy

**Static Assets** (JS, CSS, images):
- Cache-Control: `public, max-age=31536000, immutable`
- Cached for 1 year
- Versioned filenames ensure cache busting

**HTML Files**:
- Cache-Control: `no-cache`
- Always fetches fresh content
- Ensures latest version served

**Error Responses**:
- Cache-Control: `max-age=300` (5 minutes)
- Balances freshness with performance

### Performance Commands

```bash
# Test response time
curl -w "Response time: %{time_total}s\n" \
  -o /dev/null -s https://d2v0vx81hk5vb7.cloudfront.net

# Check cache headers
curl -I https://d2v0vx81hk5vb7.cloudfront.net/static/js/main.601d032c.js | grep -i cache

# View CloudFront cache statistics
aws cloudfront get-distribution-config --id E3EMVAQT1LTAMX \
  --query 'DistributionConfig.DefaultCacheBehavior.CachePolicyId'
```

---

## 🔧 Troubleshooting

### Issue: Application not loading

**Check CloudFront status:**
```bash
aws cloudfront get-distribution --id E3EMVAQT1LTAMX \
  --query 'Distribution.Status' --output text
```
Expected: `Deployed`

**Check if files exist in S3:**
```bash
aws s3 ls s3://react-landing-page-template-1772382836/index.html
```

**Invalidate CloudFront cache:**
```bash
aws cloudfront create-invalidation \
  --distribution-id E3EMVAQT1LTAMX \
  --paths "/*"
```

### Issue: Changes not reflecting

**Solution:** Invalidate CloudFront cache after deployment
```bash
aws cloudfront create-invalidation \
  --distribution-id E3EMVAQT1LTAMX \
  --paths "/*"
```

**Check invalidation status:**
```bash
aws cloudfront list-invalidations --distribution-id E3EMVAQT1LTAMX
```

### Issue: 403 or 404 errors

**Verify S3 bucket policy allows CloudFront OAI:**
```bash
aws s3api get-bucket-policy \
  --bucket react-landing-page-template-1772382836 \
  --query Policy --output text | jq .
```

**Check custom error responses:**
```bash
aws cloudfront get-distribution-config --id E3EMVAQT1LTAMX \
  --query 'DistributionConfig.CustomErrorResponses'
```

---

## 🗑️ Cleanup

### Delete All Resources

**Using the destroy script:**
```bash
./scripts/destroy.sh
```

**Manual cleanup:**
```bash
# Delete CloudFormation stack (includes all resources)
aws cloudformation delete-stack \
  --stack-name React-Landing-Page-Template-1772382836-Stack

# Wait for deletion to complete
aws cloudformation wait stack-delete-complete \
  --stack-name React-Landing-Page-Template-1772382836-Stack

# Verify deletion
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1772382836-Stack 2>&1 | grep -i "not exist"
```

**Note:** The S3 bucket has auto-delete configured, so all files will be automatically removed when the stack is deleted.

---

## 📋 Deployment Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        Internet                              │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
                    ┌──────────────────┐
                    │   CloudFront     │
                    │   Distribution   │
                    │   E3EMVAQT1LTAMX │
                    └──────────────────┘
                              │
                    ┌─────────┴─────────┐
                    │                   │
                    ▼                   ▼
          ┌──────────────────┐  ┌──────────────┐
          │  CloudFront      │  │  CloudFront  │
          │  Function        │  │  Cache       │
          │  (URL Rewrite)   │  │  Policy      │
          └──────────────────┘  └──────────────┘
                    │
                    ▼
          ┌──────────────────┐
          │  Origin Access   │
          │  Identity (OAI)  │
          └──────────────────┘
                    │
                    ▼
          ┌──────────────────────────────────────┐
          │         S3 Bucket                    │
          │  react-landing-page-template-...     │
          │                                      │
          │  • 92 files (2.9 MB)                │
          │  • AES256 encryption                │
          │  • Public access blocked            │
          └──────────────────────────────────────┘
```

---

## 📝 Deployment Summary

| Resource | Value |
|----------|-------|
| **Application URL** | https://d2v0vx81hk5vb7.cloudfront.net |
| **Stack Name** | React-Landing-Page-Template-1772382836-Stack |
| **S3 Bucket** | react-landing-page-template-1772382836 |
| **CloudFront ID** | E3EMVAQT1LTAMX |
| **Region** | us-east-1 |
| **Status** | ✅ Deployed |
| **Files** | 92 files (2.9 MB) |
| **Protocol** | HTTPS (HTTP/2) |
| **CDN** | CloudFront (US, Canada, Europe) |

---

## 🔗 Useful Links

### AWS Console
- [CloudFormation Stack](https://console.aws.amazon.com/cloudformation/home?region=us-east-1#/stacks)
- [S3 Bucket](https://s3.console.aws.amazon.com/s3/buckets/react-landing-page-template-1772382836)
- [CloudFront Distribution](https://console.aws.amazon.com/cloudfront/home?region=us-east-1#distribution-settings:E3EMVAQT1LTAMX)

### Documentation
- [AWS CDK Documentation](https://docs.aws.amazon.com/cdk/)
- [CloudFront Documentation](https://docs.aws.amazon.com/cloudfront/)
- [S3 Documentation](https://docs.aws.amazon.com/s3/)

---

## 🆘 Support

### Common Tasks

**View all stack resources:**
```bash
aws cloudformation describe-stack-resources \
  --stack-name React-Landing-Page-Template-1772382836-Stack \
  --query 'StackResources[*].[ResourceType,LogicalResourceId,ResourceStatus]' \
  --output table
```

**Export stack outputs to file:**
```bash
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1772382836-Stack \
  --query 'Stacks[0].Outputs' > stack-outputs.json
```

**Get CloudFront URL:**
```bash
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1772382836-Stack \
  --query 'Stacks[0].Outputs[?OutputKey==`CloudFrontURL`].OutputValue' \
  --output text
```

### Need Help?

- Check the [DEPLOYMENT-SUMMARY.md](./DEPLOYMENT-SUMMARY.md) for detailed script documentation
- Review CloudFormation events for deployment issues
- Check CloudFront distribution status
- Verify S3 bucket contents

---

## 📅 Deployment History

| Date | Version | Changes |
|------|---------|---------|
| March 1, 2026 | 1.0.0 | Initial deployment |
|  |  | - React application deployed |
|  |  | - CloudFront CDN configured |
|  |  | - S3 bucket with 92 files |
|  |  | - HTTPS enforced |
|  |  | - HTTP/2 enabled |

---

## ✅ Deployment Checklist

- [x] Application built successfully
- [x] CDK infrastructure deployed
- [x] CloudFormation stack created
- [x] S3 bucket configured
- [x] Files uploaded (92 files)
- [x] CloudFront distribution deployed
- [x] HTTPS enforcement enabled
- [x] Custom error responses configured
- [x] SPA routing working
- [x] Cache policy configured
- [x] Security settings applied
- [x] Application accessible
- [x] Documentation updated

---

**Deployment ID:** React-Landing-Page-Template-1772382836  
**Status:** ✅ Successfully Deployed  
**Last Updated:** March 1, 2026

---

## 🎉 Deployment Complete!

Your React Landing Page Template is now live and accessible at:

**🔗 https://d2v0vx81hk5vb7.cloudfront.net**

The application is:
- ✅ Deployed to AWS
- ✅ Served via CloudFront CDN
- ✅ Secured with HTTPS
- ✅ Optimized for performance
- ✅ Configured for SPA routing
- ✅ Ready for production use

For updates and maintenance, use the quick commands above or run `./scripts/deploy.sh`.
