# Deployment Scripts

This directory contains automated deployment and management scripts for the React Landing Page Template.

## 📋 Available Scripts

### 🚀 deploy.sh - Main Deployment Script

Complete deployment automation including build, bootstrap, and deploy.

**Usage:**
```bash
./scripts/deploy.sh [OPTIONS]
```

**Options:**
- `-h, --help` - Show help message
- `-s, --skip-build` - Skip React build step (use existing build)
- `-b, --force-bootstrap` - Force CDK bootstrap even if already done
- `-n, --no-approval` - Skip manual approval prompts
- `-v, --verbose` - Enable verbose output
- `--skip-bootstrap-check` - Skip checking if bootstrap is needed

**Examples:**
```bash
# Full deployment (recommended for first time)
./scripts/deploy.sh

# Quick redeploy without rebuilding
./scripts/deploy.sh --skip-build --no-approval

# Force bootstrap and deploy
./scripts/deploy.sh --force-bootstrap

# Verbose deployment
./scripts/deploy.sh --verbose
```

**What it does:**
1. ✅ Checks prerequisites (Node.js, AWS CLI, CDK, credentials)
2. ✅ Builds React application (`yarn build`)
3. ✅ Installs CDK dependencies
4. ✅ Bootstraps CDK (if needed)
5. ✅ Synthesizes CloudFormation template
6. ✅ Deploys stack to AWS
7. ✅ Displays outputs and application URL

---

### 🔄 update.sh - Quick Update Script

Fast redeployment after code changes. Optimized for frequent updates.

**Usage:**
```bash
./scripts/update.sh
```

**What it does:**
- Rebuilds the React application
- Skips bootstrap check (faster)
- Deploys without approval prompts
- Perfect for iterative development

**Use case:**
```bash
# Make changes to your React code
vim src/App.js

# Quick redeploy
./scripts/update.sh
```

---

### 📊 status.sh - Status Check Script

Check deployment status and retrieve information.

**Usage:**
```bash
./scripts/status.sh
```

**What it shows:**
- ✅ AWS account and region
- ✅ Stack deployment status
- ✅ Stack outputs (CloudFront URL, bucket name, etc.)
- ✅ Application URL with accessibility test
- ✅ List of all stack resources
- ✅ Resource status

**Example output:**
```
📊 DEPLOYMENT STATUS
Account: 123456789012
Region: us-east-1
Stack: React-Landing-Page-Template-1772211286-Stack

✓ Stack Status: UPDATE_COMPLETE

📤 STACK OUTPUTS
DistributionUrl: https://d1234567890.cloudfront.net
BucketName: react-landing-page-template-1772211286-website
...

🌐 APPLICATION URL
Application URL: https://d1234567890.cloudfront.net
✓ Application is accessible
```

---

### 🗑️ destroy.sh - Resource Cleanup Script

Safely remove all AWS resources created by the stack.

**Usage:**
```bash
./scripts/destroy.sh
```

**Safety features:**
- ⚠️ Requires double confirmation
- ⚠️ Shows all resources to be deleted
- ⚠️ Type "DESTROY" to confirm

**What it removes:**
- S3 bucket and all contents
- CloudFront distribution
- CloudFront Function
- Origin Access Control
- Security headers policy
- IAM roles and policies

**⚠️ WARNING:** This action cannot be undone!

---

## 🔧 Prerequisites

All scripts require:

- **Node.js** (v14+) - [Download](https://nodejs.org/)
- **npm or Yarn** - Package manager
- **AWS CLI** - [Installation Guide](https://aws.amazon.com/cli/)
- **AWS CDK** - Install with: `npm install -g aws-cdk`
- **AWS Credentials** - Configure with: `aws configure`

### Verify Prerequisites

```bash
node --version
npm --version
aws --version
cdk --version
aws sts get-caller-identity
```

---

## 📖 Common Workflows

### First-Time Deployment

```bash
# 1. Configure AWS credentials
aws configure

# 2. Deploy everything
./scripts/deploy.sh

# 3. Check status
./scripts/status.sh
```

### Update After Code Changes

```bash
# Make your changes
vim src/components/MyComponent.js

# Quick update deployment
./scripts/update.sh
```

### Check Current Status

```bash
./scripts/status.sh
```

### Complete Cleanup

```bash
./scripts/destroy.sh
```

---

## 🎯 Deployment Configuration

All scripts use the following configuration:

**Deployment ID:** `React-Landing-Page-Template-1772211286`  
**Stack Name:** `React-Landing-Page-Template-1772211286-Stack`  
**S3 Bucket:** `react-landing-page-template-1772211286-website`

This ensures no conflicts with other deployments.

---

## ⏱️ Typical Deployment Times

| Operation | Time | Notes |
|-----------|------|-------|
| First deployment | 10-15 min | Includes CloudFront distribution setup |
| Update deployment | 3-5 min | Faster cache invalidation only |
| Build only | 1-2 min | React compilation |
| Bootstrap (first time) | 2-3 min | One-time per account/region |
| Destroy | 5-10 min | CloudFront takes longest to delete |

---

## 🐛 Troubleshooting

### Script Permission Denied

```bash
chmod +x scripts/*.sh
```

### AWS Credentials Not Found

```bash
aws configure
# or
export AWS_PROFILE=your-profile
```

### CDK Not Bootstrapped

```bash
cd infra
npx cdk bootstrap
```

### Build Directory Not Found

```bash
# Build the app first
yarn build
# or
./scripts/deploy.sh
```

### Stack Already Exists Error

If you get a stack already exists error:
```bash
# Check status first
./scripts/status.sh

# Update existing stack
./scripts/update.sh

# Or destroy and redeploy
./scripts/destroy.sh
./scripts/deploy.sh
```

---

## 📝 Environment Variables

Scripts support the following environment variables:

```bash
# Use specific AWS profile
export AWS_PROFILE=production

# Override default region
export AWS_REGION=us-west-2

# CDK environment
export CDK_DEFAULT_ACCOUNT=123456789012
export CDK_DEFAULT_REGION=us-east-1
```

**Example:**
```bash
AWS_PROFILE=production ./scripts/deploy.sh
```

---

## 🔒 Security Notes

- Scripts use your AWS credentials from AWS CLI configuration
- No credentials are stored in the scripts
- All resources are created with proper IAM policies
- S3 buckets are private by default
- HTTPS-only CloudFront distributions

---

## 💡 Tips & Best Practices

### 1. Test in Development First

```bash
# Use a dev profile
AWS_PROFILE=dev ./scripts/deploy.sh
```

### 2. Use Verbose Mode for Debugging

```bash
./scripts/deploy.sh --verbose
```

### 3. Skip Build for Infrastructure-Only Changes

```bash
# When only CDK code changed
./scripts/deploy.sh --skip-build
```

### 4. Check Status Before Deploying

```bash
./scripts/status.sh
```

### 5. Regular Updates

```bash
# Use update.sh for frequent deployments
./scripts/update.sh
```

---

## 📚 Additional Resources

- [AWS CDK Documentation](https://docs.aws.amazon.com/cdk/)
- [CloudFormation User Guide](https://docs.aws.amazon.com/cloudformation/)
- [Main README](../README.md)
- [Infrastructure README](../infra/README.md)
- [Quick Start Guide](../infra/QUICK_START.md)

---

## 🆘 Getting Help

If you encounter issues:

1. Check the error message carefully
2. Run `./scripts/status.sh` to see current state
3. Check AWS CloudFormation console for stack events
4. Review CloudWatch logs
5. Use `--verbose` flag for detailed output

---

## 📋 Script Maintenance

Scripts are located in: `/tmp/deployment-agent-repos/React-Landing-Page-Template/scripts/`

All scripts are:
- ✅ Executable (`chmod +x`)
- ✅ Self-documented with help messages
- ✅ Error-handled with proper exit codes
- ✅ Colored output for better readability

---

*Last updated: February 27, 2026*  
*Deployment ID: React-Landing-Page-Template-1772211286*
