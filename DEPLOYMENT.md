# Deployment Summary

**Deployment ID:** React-Landing-Page-Template-1772798486
**Repository:** React-Landing-Page-Template
**Framework:** create-react-app
**Deployed:** 2026-03-06
**Status:** ✅ Live

---

## 🌐 Deployment URL

**https://d2cv8s1wg9n2qw.cloudfront.net**

---

## AWS Stack Outputs

| Output | Value |
|---|---|
| **CloudFront URL** | `https://d2cv8s1wg9n2qw.cloudfront.net` |
| **CloudFront Distribution ID** | `E1EM83GD5PGWK8` |
| **S3 Bucket** | `react-landing-page-template-1772798486` |
| **CDK Stack** | `React-Landing-Page-Template-1772798486` |
| **AWS Account** | `002255676568` |
| **AWS Region** | `us-east-1` |
| **Deployment Branch** | `deploy-to-aws-React-Landing-Page-Template-1772798486` |

---

## Infrastructure

- **S3 Bucket** — Hosts all static build assets (`build/` directory, 92 files)
- **CloudFront Distribution** — CDN with Origin Access Control (OAC), SPA rewrite function for client-side routing
- **CDK Stack** — `React-Landing-Page-Template-1772798486` (`CREATE_COMPLETE`)

### Cache Strategy

| Asset Type | Cache-Control |
|---|---|
| Hashed JS/CSS bundles, images, fonts | `public, max-age=31536000, immutable` |
| `index.html`, `*.json` manifests | `no-cache, no-store, must-revalidate` |

---

## Quick Commands

### Redeploy (build + upload + invalidate)
```bash
# Build
npm run build

# Upload hashed assets (long-lived cache)
aws s3 sync build/ s3://react-landing-page-template-1772798486/ \
  --delete \
  --exclude "index.html" --exclude "*.json" \
  --cache-control "public, max-age=31536000, immutable"

# Upload index.html + JSON (no-cache)
aws s3 sync build/ s3://react-landing-page-template-1772798486/ \
  --exclude "*" --include "index.html" --include "*.json" \
  --cache-control "no-cache, no-store, must-revalidate"

# Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id E1EM83GD5PGWK8 \
  --paths "/*"
```

### Validate Stack
```bash
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1772798486 \
  --query 'Stacks[0].StackStatus' \
  --output text
```

### Destroy Stack
```bash
cd infra && npx cdk destroy --force \
  -c deploymentId=React-Landing-Page-Template-1772798486
```
