# Deployment — React-Landing-Page-Template-1772802500

_Deployed: 2026-03-06 UTC_

## 🌐 Live URL

**https://d2vx8woe2q2l0z.cloudfront.net**

---

## Stack Outputs

| Output | Value |
|---|---|
| **CloudFront URL** | `https://d2vx8woe2q2l0z.cloudfront.net` |
| **CloudFront Distribution ID** | `EEUTL393O8QL7` |
| **S3 Bucket** | `react-landing-page-template-1772802500` |
| **CloudFormation Stack** | `React-Landing-Page-Template-1772802500` |
| **AWS Account** | `002255676568` |
| **AWS Region** | `us-east-1` |

---

## Project Info

| Property | Value |
|---|---|
| **Framework** | Create React App |
| **Build Command** | `npm run build` |
| **Output Directory** | `build/` |
| **Deployment Branch** | `deploy-to-aws-React-Landing-Page-Template-1772802500` |

---

## Quick Commands

### View live site
```
open https://d2vx8woe2q2l0z.cloudfront.net
```

### Re-deploy after changes
```bash
# 1. Build
npm run build

# 2. Sync hashed assets (long-lived cache)
aws s3 sync build/ s3://react-landing-page-template-1772802500/ \
  --delete \
  --exclude "index.html" --exclude "*.json" \
  --cache-control "public, max-age=31536000, immutable"

# 3. Sync entry points (no-cache)
aws s3 sync build/ s3://react-landing-page-template-1772802500/ \
  --exclude "*" \
  --include "index.html" --include "*.json" \
  --cache-control "no-cache, no-store, must-revalidate"

# 4. Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id EEUTL393O8QL7 \
  --paths "/*"
```

### Invalidate CloudFront cache only
```bash
aws cloudfront create-invalidation \
  --distribution-id EEUTL393O8QL7 \
  --paths "/*"
```

### Check CloudFormation stack status
```bash
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1772802500 \
  --query 'Stacks[0].StackStatus' \
  --output text
```

### Tear down all AWS resources
```bash
cd infra && npx cdk destroy \
  -c deploymentId=React-Landing-Page-Template-1772802500 \
  --force
```

---

## Infrastructure

- **S3 Bucket** — private, blocked public access, OAC-restricted
- **CloudFront Distribution** — HTTPS only, HTTP→HTTPS redirect, SPA 404→index.html fallback
- **Origin Access Control (OAC)** — CloudFront-only S3 access
- **CloudFront Function** — SPA URL rewrite for client-side routing
- **Price Class** — PriceClass_100 (US / EU / Asia edge locations)
