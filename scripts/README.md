# Deployment Scripts

This directory contains scripts for managing the AWS deployment of the React application.

## Scripts Overview

### 🚀 `deploy.sh` - Full Deployment

Complete end-to-end deployment script that:
- Checks prerequisites (Node.js, npm, AWS CLI, CDK)
- Validates AWS credentials
- Installs dependencies
- Builds the React application
- Compiles CDK infrastructure
- Bootstraps CDK (if needed)
- Deploys CloudFormation stack
- Uploads files to S3
- Invalidates CloudFront cache

**Usage:**
```bash
./scripts/deploy.sh
```

**Environment Variables:**
```bash
DEPLOYMENT_ID=your-custom-id ./scripts/deploy.sh
```

**Time:** ~15-20 minutes (first deployment)

---

### ⚡ `update.sh` - Quick Update

Fast redeployment for code changes only:
- Rebuilds React application
- Uploads to existing S3 bucket
- Invalidates CloudFront cache
- Skips infrastructure changes

**Usage:**
```bash
./scripts/update.sh
```

**Time:** ~2-5 minutes

**Use When:**
- Deploying code changes
- Updating content
- No infrastructure changes needed

---

### 🔍 `status.sh` - Deployment Status

Shows current deployment information:
- Deployment ID
- Stack name and status
- CloudFront URL
- S3 bucket name
- Distribution ID
- CloudFormation stack status

**Usage:**
```bash
./scripts/status.sh
```

---

### 🗑️ `destroy.sh` - Remove Deployment

Destroys all AWS resources:
- Deletes CloudFront distribution
- Empties and deletes S3 bucket
- Removes CloudFormation stack

**Usage:**
```bash
./scripts/destroy.sh
```

**Warning:** This action is irreversible! You will be prompted to confirm.

**Time:** ~10-15 minutes

---

## Prerequisites

All scripts require:
- **Node.js** (v14 or later)
- **npm** (v6 or later)
- **AWS CLI** (v2 recommended)
- **AWS CDK** (installed globally or via npx)
- **AWS Credentials** configured (`aws configure`)

---

## Deployment Workflow

### First Time Deployment

```bash
# 1. Deploy everything
./scripts/deploy.sh

# 2. Check status
./scripts/status.sh

# 3. Visit the CloudFront URL shown in the output
```

### Updating Code

```bash
# Make code changes to React app
# Then run quick update:
./scripts/update.sh
```

### Full Redeployment

```bash
# If infrastructure changed:
./scripts/deploy.sh
```

### Cleanup

```bash
# Remove all resources:
./scripts/destroy.sh
```

---

## Configuration

### Deployment ID

Default: `React-Landing-Page-Template-1772382836`

Override with environment variable:
```bash
export DEPLOYMENT_ID="my-custom-deployment-id"
./scripts/deploy.sh
```

### AWS Region

Uses AWS CLI configured region:
```bash
aws configure get region
```

Or set explicitly:
```bash
export AWS_DEFAULT_REGION=us-west-2
./scripts/deploy.sh
```

---

## Output Files

### `cdk-outputs.json`

Generated in repository root after deployment. Contains:
- CloudFront URL
- Distribution ID
- S3 bucket name
- Stack outputs

**Example:**
```json
{
  "React-Landing-Page-Template-1772382836-Stack": {
    "CloudFrontURL": "https://d123abc.cloudfront.net",
    "DistributionId": "E1234567890ABC",
    "BucketName": "react-landing-page-template-1772382836"
  }
}
```

---

## Troubleshooting

### Script Permission Denied

```bash
chmod +x scripts/*.sh
```

### AWS Credentials Not Found

```bash
aws configure
# Enter Access Key ID, Secret Key, Region
```

### CDK Not Bootstrapped

The deploy script handles this automatically. Manual bootstrap:
```bash
cd infra
npx cdk bootstrap
```

### Stack Already Exists

Use a different deployment ID:
```bash
DEPLOYMENT_ID="my-app-$(date +%s)" ./scripts/deploy.sh
```

### Build Fails

Check Node.js version:
```bash
node --version  # Should be v14+
npm --version   # Should be v6+
```

Install dependencies:
```bash
npm install
```

---

## Manual Deployment Steps

If you prefer manual control:

```bash
# 1. Install dependencies
npm install
cd infra && npm install && cd ..

# 2. Build React app
npm run build

# 3. Build CDK
cd infra && npm run build && cd ..

# 4. Deploy infrastructure
cd infra
export DEPLOYMENT_ID="React-Landing-Page-Template-1772382836"
npx cdk deploy --require-approval never --outputs-file ../cdk-outputs.json

# 5. Upload to S3
bucket_name=$(cat ../cdk-outputs.json | grep BucketName | cut -d'"' -f4)
aws s3 sync ../build/ s3://${bucket_name}/ --delete

# 6. Invalidate CloudFront
distribution_id=$(cat ../cdk-outputs.json | grep DistributionId | cut -d'"' -f4)
aws cloudfront create-invalidation --distribution-id ${distribution_id} --paths "/*"
```

---

## Security Notes

- S3 bucket is **private** (no public access)
- CloudFront uses **Origin Access Identity** for secure S3 access
- All traffic uses **HTTPS** (HTTP redirects to HTTPS)
- S3 objects are **encrypted at rest**
- Bucket is **emptied automatically** on stack destruction

---

## Cost Estimation

**Monthly costs (light usage):**
- S3 Storage: ~$0.50
- CloudFront: ~$1-5 (first 1TB free tier)
- CDK/CloudFormation: Free

**Total: ~$1.50-5.50/month**

Note: Costs vary by region and usage.

---

## Support

For issues with:
- **Scripts**: Check script output and error messages
- **AWS Resources**: Check CloudFormation console
- **React Build**: Check `npm run build` output
- **CDK**: Check `infra/` directory

Run with verbose output:
```bash
set -x  # Enable bash debug mode
./scripts/deploy.sh
```
