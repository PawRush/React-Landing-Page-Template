# Deployment Scripts

This directory contains automation scripts for deploying, managing, and destroying the React Landing Page on AWS.

## 📁 Scripts Overview

### 🚀 deploy.sh
**Main deployment script** - Automates the complete deployment process.

**What it does:**
- ✅ Checks prerequisites (Node.js, AWS CLI, credentials)
- ✅ Builds the React application
- ✅ Compiles CDK infrastructure (TypeScript → JavaScript)
- ✅ Bootstraps CDK (if needed)
- ✅ Synthesizes CloudFormation template
- ✅ Deploys stack to AWS
- ✅ Displays deployment outputs (CloudFront URL)

**Usage:**
```bash
# Full deployment
./scripts/deploy.sh

# Skip build (if already built)
./scripts/deploy.sh --skip-build

# Skip bootstrap (if already done)
./scripts/deploy.sh --skip-bootstrap

# Use specific AWS profile
./scripts/deploy.sh --profile production

# Deploy to specific region
./scripts/deploy.sh --region us-west-2

# Verbose output
./scripts/deploy.sh --verbose

# Show help
./scripts/deploy.sh --help
```

**Time:** 15-25 minutes (first deployment), 5-10 minutes (updates)

---

### 📊 check-status.sh
**Status monitoring script** - Checks the deployment status and health.

**What it shows:**
- CloudFormation stack status
- CloudFront distribution status
- S3 bucket contents
- Stack outputs (URLs, IDs)

**Usage:**
```bash
# Check status
./scripts/check-status.sh

# With specific profile
./scripts/check-status.sh --profile production

# Specific region
./scripts/check-status.sh --region us-west-2
```

**Time:** < 10 seconds

---

### 🗑️ destroy.sh
**Stack destruction script** - Safely removes all AWS resources.

**What it deletes:**
- ❌ CloudFormation stack
- ❌ S3 bucket (all contents)
- ❌ CloudFront distribution
- ❌ Origin Access Control
- ❌ CloudFront Function
- ❌ Security Headers Policy
- ❌ All associated resources

**Usage:**
```bash
# Interactive (prompts for confirmation)
./scripts/destroy.sh

# Force destruction (no prompt)
./scripts/destroy.sh --force

# With specific profile
./scripts/destroy.sh --profile production

# Show help
./scripts/destroy.sh --help
```

**⚠️ WARNING:** This is irreversible! All data will be permanently deleted.

**Time:** 10-15 minutes

---

## 🔧 Common Scenarios

### First-Time Deployment
```bash
# 1. Deploy everything
./scripts/deploy.sh

# 2. Check status
./scripts/check-status.sh

# 3. Visit the CloudFront URL from outputs
```

### Update Existing Deployment
```bash
# 1. Make changes to your React app
# 2. Deploy (build + update)
./scripts/deploy.sh

# Or skip build if not needed
./scripts/deploy.sh --skip-build --skip-bootstrap
```

### Check Deployment Health
```bash
./scripts/check-status.sh
```

### Remove Deployment
```bash
# With confirmation prompt
./scripts/destroy.sh

# Skip confirmation (use with caution!)
./scripts/destroy.sh --force
```

---

## 🔐 AWS Profile & Region

All scripts support `--profile` and `--region` flags:

```bash
# Use production profile
./scripts/deploy.sh --profile production

# Deploy to eu-west-1
./scripts/deploy.sh --region eu-west-1

# Combine both
./scripts/deploy.sh --profile prod --region ap-southeast-1
```

---

## 📋 Prerequisites

Before running any script, ensure you have:

✅ **Node.js 18+**
```bash
node --version
```

✅ **npm or yarn**
```bash
npm --version
# or
yarn --version
```

✅ **AWS CLI configured**
```bash
aws --version
aws configure list
```

✅ **Valid AWS credentials**
```bash
aws sts get-caller-identity
```

---

## 🎯 Deployment Configuration

All scripts use the same deployment configuration:

- **Deployment ID:** `React-Landing-Page-Template-1772444667`
- **Stack Name:** `React-Landing-Page-Template-1772444667-Stack`
- **S3 Bucket:** `react-landing-page-template-1772444667-website`
- **Framework:** React (Create React App)
- **Build Output:** `build/`
- **Infrastructure:** `infra/`

---

## 📊 Script Output

### deploy.sh output includes:
```
✓ Prerequisites check
✓ Dependency installation status
✓ Build completion status
✓ CDK compilation status
✓ Bootstrap status (if applicable)
✓ CloudFormation synthesis
✓ Deployment progress
✓ Stack outputs (CloudFront URL, bucket name, etc.)
✓ Total deployment time
```

### check-status.sh output includes:
```
✓ Stack status and creation time
✓ Stack outputs (URLs, IDs)
✓ CloudFront distribution status
✓ S3 bucket file count and size
```

### destroy.sh output includes:
```
✓ Resources to be deleted
✓ Confirmation prompt
✓ Destruction progress
✓ Cleanup confirmation
```

---

## 🚨 Troubleshooting

### Script won't execute
```bash
# Make scripts executable
chmod +x scripts/*.sh
```

### AWS credentials not found
```bash
# Configure AWS CLI
aws configure

# Or use environment variables
export AWS_ACCESS_KEY_ID=your_key
export AWS_SECRET_ACCESS_KEY=your_secret
export AWS_DEFAULT_REGION=us-east-1
```

### CDK bootstrap needed
```bash
# Bootstrap CDK (only needed once per account/region)
cd infra
npx cdk bootstrap
```

### Build fails
```bash
# Install dependencies
yarn install

# Clean and rebuild
rm -rf build/ node_modules/
yarn install
yarn build
```

### Deployment fails
```bash
# Check verbose output
./scripts/deploy.sh --verbose

# Check AWS CloudFormation console
aws cloudformation describe-stack-events --stack-name React-Landing-Page-Template-1772444667-Stack
```

---

## 🔄 CI/CD Integration

These scripts are designed to work in CI/CD pipelines:

### GitHub Actions Example
```yaml
- name: Deploy to AWS
  run: ./scripts/deploy.sh --skip-bootstrap
  env:
    AWS_ACCESS_KEY_ID: ${{ secrets.AWS_ACCESS_KEY_ID }}
    AWS_SECRET_ACCESS_KEY: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
    AWS_DEFAULT_REGION: us-east-1
```

### GitLab CI Example
```yaml
deploy:
  script:
    - ./scripts/deploy.sh --skip-bootstrap
  only:
    - main
```

---

## 💰 Cost Considerations

Running these scripts will incur AWS costs:

**Typical costs (per month):**
- S3 Storage: $0.10 - $0.50
- CloudFront: $1 - $30
- Data Transfer: $0.50 - $25

**Total:** ~$2-$60/month depending on traffic

**Free Tier:** New AWS accounts get 12 months of free tier which covers most development/testing.

---

## 📚 Additional Resources

- **CDK Documentation:** https://docs.aws.amazon.com/cdk/
- **CloudFront Pricing:** https://aws.amazon.com/cloudfront/pricing/
- **S3 Pricing:** https://aws.amazon.com/s3/pricing/
- **AWS CLI Configuration:** https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-files.html

---

## 🆘 Support

If you encounter issues:

1. **Check verbose output:** `./scripts/deploy.sh --verbose`
2. **Verify prerequisites:** All tools installed and configured
3. **Check AWS Console:** CloudFormation events and logs
4. **Review CDK docs:** https://docs.aws.amazon.com/cdk/

---

## 📝 Script Maintenance

These scripts are configured for:
- **Deployment ID:** `React-Landing-Page-Template-1772444667`
- **Framework:** React (Create React App)
- **Build Command:** `yarn build` or `npm run build`
- **Build Output:** `build/` directory

If you need to modify these, update the variables at the top of each script.

---

**Last Updated:** March 2026  
**Version:** 1.0.0  
**Deployment ID:** React-Landing-Page-Template-1772444667
