# Deployment Scripts

This directory contains automated deployment scripts for the React Landing Page Template.

## Available Scripts

### 🚀 deploy.sh

**Purpose:** Automated deployment of the React application to AWS

**What it does:**
1. **Pre-flight Checks** - Verifies all required tools and AWS credentials
2. **Install Dependencies** - Installs frontend and CDK dependencies
3. **Build Application** - Creates production build of React app
4. **CDK Bootstrap** - Initializes CDK in AWS account (if needed)
5. **Build CDK** - Compiles TypeScript infrastructure code
6. **Synthesize Stack** - Generates CloudFormation template
7. **Deploy to AWS** - Creates/updates S3, CloudFront, and all resources
8. **Display Outputs** - Shows CloudFront URL and deployment info

**Usage:**
```bash
# From project root
./scripts/deploy.sh

# Or with custom deployment ID
DEPLOYMENT_ID="my-custom-id" ./scripts/deploy.sh
```

**Requirements:**
- Node.js (v14+)
- npm or yarn
- AWS CLI configured with credentials
- AWS CDK CLI installed

**Duration:** ~10-15 minutes (mostly CloudFront propagation)

---

### 🗑️ destroy.sh

**Purpose:** Destroy all AWS resources created by deployment

**What it does:**
1. Confirms destruction with user
2. Destroys CloudFormation stack
3. Deletes S3 bucket and all contents
4. Removes CloudFront distribution
5. Cleans up local output files

**Usage:**
```bash
# From project root
./scripts/destroy.sh

# Or with custom deployment ID
DEPLOYMENT_ID="my-custom-id" ./scripts/destroy.sh
```

**Warning:** ⚠️ This action is irreversible!

---

## Configuration

### Deployment ID

Default: `React-Landing-Page-Template-1772189649`

The deployment ID is used to name all AWS resources:
- Stack: `{deployment-id}-stack`
- S3 Bucket: `{deployment-id}-bucket` (lowercase)
- CloudFront Function: `{deployment-id}-url-rewrite`
- OAC: `{deployment-id}-OAC`

Override with environment variable:
```bash
export DEPLOYMENT_ID="my-custom-deployment"
./scripts/deploy.sh
```

### AWS Configuration

Scripts use AWS CLI default configuration:
- Account: From `aws sts get-caller-identity`
- Region: From `aws configure get region` (default: us-east-1)

Set region explicitly:
```bash
export AWS_DEFAULT_REGION="us-west-2"
./scripts/deploy.sh
```

---

## Deployment Output

After successful deployment, you'll see:

```
╔════════════════════════════════════════════════════════════════╗
║                                                                ║
║                  🎉 DEPLOYMENT SUCCESSFUL! 🎉                  ║
║                                                                ║
║  Total Duration: 12m 34s                                       ║
║                                                                ║
╚════════════════════════════════════════════════════════════════╝

[SUCCESS] 🚀 Application URL: https://d111111abcdef8.cloudfront.net

Stack Outputs:
- DistributionDomainName: d111111abcdef8.cloudfront.net
- DistributionId: E1234ABCDEF567
- BucketName: react-landing-page-template-1772189649-bucket
- WebsiteURL: https://d111111abcdef8.cloudfront.net
```

---

## Troubleshooting

### "AWS credentials not configured"
```bash
aws configure
# Enter AWS Access Key ID, Secret Access Key, and default region
```

### "CDK is not installed"
```bash
npm install -g aws-cdk
```

### "Build directory not found"
Check that `yarn build` or `npm run build` completes successfully.

### "Stack already exists"
If the stack exists but deployment fails, you may need to manually delete it:
```bash
./scripts/destroy.sh
./scripts/deploy.sh
```

### CloudFront Propagation
CloudFront distributions take 10-15 minutes to fully deploy globally. The stack shows as complete, but the URL may not be accessible immediately.

---

## Script Features

### ✅ Safety Features
- Pre-flight checks before deployment
- Error handling (exits on any error)
- Confirmation prompt for destruction
- Build verification before deploy

### 📊 Progress Tracking
- Colored output (info, success, warning, error)
- Phase-by-phase headers
- Duration tracking
- Build size reporting

### 🔧 Flexibility
- Auto-detects yarn or npm
- Environment variable configuration
- Works from any directory
- Cleanup on exit

### 📝 Output Files
- `infra/outputs.json` - Stack outputs (CloudFront URL, etc.)
- Build artifacts in `build/`
- CDK synthesized templates in `infra/cdk.out/`

---

## Manual Deployment Steps

If you prefer to run commands manually:

```bash
# 1. Install dependencies
yarn install
cd infra && npm install && cd ..

# 2. Build application
yarn build

# 3. Bootstrap CDK (first time only)
cd infra && npx cdk bootstrap && cd ..

# 4. Build infrastructure
cd infra && npm run build && cd ..

# 5. Deploy
cd infra && npx cdk deploy && cd ..
```

---

## Next Steps After Deployment

1. **Test the Application**
   - Visit the CloudFront URL
   - Test all routes and navigation
   - Check browser console for errors
   - Verify assets load correctly

2. **Custom Domain (Optional)**
   - Register domain in Route53
   - Create SSL certificate in ACM
   - Update CDK stack with domain config
   - Redeploy

3. **Monitoring (Optional)**
   - Set up CloudWatch alarms
   - Enable CloudFront access logs
   - Monitor S3 bucket metrics

4. **CI/CD (Optional)**
   - Integrate scripts with GitHub Actions
   - Add automated testing before deploy
   - Set up staging environment

---

## Cost Estimation

Running these scripts will create billable AWS resources:

**Estimated Monthly Cost (moderate traffic):**
- S3: ~$0.50
- CloudFront: ~$9.00
- Total: ~$10/month

**Free Tier Benefits (first 12 months):**
- CloudFront: 1TB data transfer + 10M requests/month
- S3: 5GB storage + 20K GET requests/month

---

## Support

For issues or questions:
- Review `infra/README-DEPLOYMENT.md` for detailed infrastructure docs
- Check AWS CloudFormation console for stack events
- View CloudWatch logs for errors
- Consult AWS CDK documentation

---

**Deployment ID:** React-Landing-Page-Template-1772189649  
**Created:** 2026-02-27  
**Version:** 1.0.0
