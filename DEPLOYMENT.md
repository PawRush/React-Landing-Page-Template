# Deployment Summary — React-Landing-Page-Template

## 🌐 Live URL

https://d17v76e5om51wu.cloudfront.net

## Stack Outputs

| Key | Value |
|-----|-------|
| **Stack Name** | `React-Landing-Page-Template-1772787880` |
| **Stack Status** | `CREATE_COMPLETE` |
| **AWS Region** | `us-east-1` |
| **S3 Bucket** | `react-landing-page-template-1772787880` |
| **CloudFront Distribution ID** | `E7DHJD8OZ21Y7` |
| **CloudFront URL** | `https://d17v76e5om51wu.cloudfront.net` |

## Infrastructure

- **S3 Bucket** — private, AES-256 encrypted, blocks all public access; served exclusively via CloudFront OAC
- **CloudFront Distribution** — HTTPS only (redirect HTTP→HTTPS), gzip compression, `PriceClass_100` (US/Canada/Europe), HTTP/2, IPv6
- **Origin Access Control (OAC)** — sigv4 signing; bucket policy grants `s3:GetObject` to CloudFront only
- **CloudFront Function** — SPA URL rewrite (`cloudfront-js-2.0`): extensionless paths → `/index.html`
- **Error Handling** — HTTP 403 & 404 → `200 /index.html` (SPA client-side routing support)

## Quick Commands

### View live site
```bash
open https://d17v76e5om51wu.cloudfront.net
```

### Build the app
```bash
yarn install --frozen-lockfile
yarn build
```

### Sync assets to S3
```bash
# Long-lived cache for hashed assets
aws s3 sync build/ s3://react-landing-page-template-1772787880/ \
  --exclude "index.html" --exclude "*.json" \
  --cache-control "public, max-age=31536000, immutable" \
  --delete

# No-cache for index.html and JSON manifests
aws s3 sync build/ s3://react-landing-page-template-1772787880/ \
  --exclude "*" --include "index.html" --include "*.json" \
  --cache-control "no-cache, no-store, must-revalidate"
```

### Invalidate CloudFront cache
```bash
aws cloudfront create-invalidation \
  --distribution-id E7DHJD8OZ21Y7 \
  --paths "/*"
```

### Full redeploy (build + sync + invalidate)
```bash
bash scripts/deploy.sh
```

### Tear down all AWS resources
```bash
cd infra && npx cdk destroy --force
```

## Stack ARN

```
arn:aws:cloudformation:us-east-1:002255676568:stack/React-Landing-Page-Template-1772787880/51fa8220-193c-11f1-953d-0afff903502f
```
