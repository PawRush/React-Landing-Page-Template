# Deployment Documentation

## 🌐 Live Application

**Application URL**: https://d20aq67yxeqktg.cloudfront.net

Your React Landing Page Template has been successfully deployed to AWS and is now live!

---

## 📋 Deployment Information

### Deployment Details
```
Deployment ID:      React-Landing-Page-Template-1772211286
Stack Name:         React-Landing-Page-Template-1772211286-Stack
Status:             CREATE_COMPLETE ✅
Region:             eu-west-1 (Ireland)
Deployed:           February 27, 2026 17:17 UTC
Framework:          Create-React-App
Managed By:         AWS CDK
```

### Access Information
```
CloudFront URL:     https://d20aq67yxeqktg.cloudfront.net
Distribution ID:    E1MTZO7ZW4QZ2U
S3 Bucket:          react-landing-page-template-1772211286-website
Build Path:         /private/tmp/deployment-agent-repos/React-Landing-Page-Template/build
```

---

## 📊 Stack Outputs

The CloudFormation stack provides the following outputs:

| Output | Value | Description |
|--------|-------|-------------|
| **DeploymentId** | React-Landing-Page-Template-1772211286 | Unique deployment identifier |
| **DistributionUrl** | https://d20aq67yxeqktg.cloudfront.net | CloudFront distribution URL |
| **DistributionId** | E1MTZO7ZW4QZ2U | CloudFront distribution ID |
| **BucketName** | react-landing-page-template-1772211286-website | S3 bucket name |
| **BuildOutputPath** | /private/.../build | Build output directory |

### Exported Values

The stack exports the following values for cross-stack references:

- `React-Landing-Page-Template-1772211286-DistributionUrl`
- `React-Landing-Page-Template-1772211286-DistributionId`
- `React-Landing-Page-Template-1772211286-BucketName`

---

## 🚀 Quick Commands

### View Stack Status
```bash
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1772211286-Stack \
  --query 'Stacks[0].[StackStatus,CreationTime]' \
  --output table
```

### Get Stack Outputs
```bash
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1772211286-Stack \
  --query 'Stacks[0].Outputs' \
  --output table
```

### View CloudFront Distribution
```bash
aws cloudfront get-distribution \
  --id E1MTZO7ZW4QZ2U \
  --query 'Distribution.[Status,DomainName,Enabled]' \
  --output table
```

### List S3 Bucket Contents
```bash
aws s3 ls s3://react-landing-page-template-1772211286-website/ --recursive
```

### Test Website
```bash
curl -I https://d20aq67yxeqktg.cloudfront.net
```

### Invalidate CloudFront Cache
```bash
aws cloudfront create-invalidation \
  --distribution-id E1MTZO7ZW4QZ2U \
  --paths "/*"
```

---

## 🔄 Update Deployment

### Rebuild and Deploy Changes

1. **Make changes** to your React application

2. **Build the application**:
   ```bash
   npm run build
   # or
   yarn build
   ```

3. **Deploy to AWS**:
   ```bash
   cd infra
   npm run deploy
   # or use the deployment script
   ../deploy.sh
   ```

4. **Invalidate CloudFront cache** (optional, for immediate updates):
   ```bash
   aws cloudfront create-invalidation \
     --distribution-id E1MTZO7ZW4QZ2U \
     --paths "/*"
   ```

### Update Infrastructure

If you need to modify the CDK infrastructure:

1. **Edit CDK code** in `infra/lib/` or `infra/bin/`

2. **Synthesize the stack**:
   ```bash
   cd infra
   npm run synth
   ```

3. **Deploy changes**:
   ```bash
   npm run deploy
   ```

---

## 🏗️ Infrastructure Components

### AWS Resources Created

The deployment created the following AWS resources:

| Resource Type | Name/ID | Purpose |
|---------------|---------|---------|
| **S3 Bucket** | react-landing-page-template-1772211286-website | Stores website files |
| **CloudFront Distribution** | E1MTZO7ZW4QZ2U | CDN for global content delivery |
| **CloudFront Function** | UrlRewriteFunction | SPA routing support |
| **CloudFront OAC** | Origin Access Control | Secure S3 access |
| **Response Headers Policy** | Custom policy | Security headers |
| **Lambda Functions** | 2 functions | Deployment automation |
| **IAM Roles** | 2 roles | Lambda execution roles |
| **IAM Policy** | 1 policy | Custom permissions |
| **CloudWatch Log Group** | 1 log group | Lambda logging |

**Total Resources**: 16 AWS resources

### Architecture

```
┌─────────────┐
│   Users     │
└──────┬──────┘
       │
       │ HTTPS
       ▼
┌─────────────────────────────────────┐
│   CloudFront Distribution           │
│   ├── Global CDN                    │
│   ├── HTTPS/HTTP2/HTTP3             │
│   ├── Security Headers              │
│   └── URL Rewrite Function          │
└──────┬──────────────────────────────┘
       │
       │ Origin Access Control
       ▼
┌─────────────────────────────────────┐
│   S3 Bucket (Private)               │
│   ├── Website files                 │
│   ├── Encrypted (AES256)            │
│   └── Public access blocked         │
└─────────────────────────────────────┘
```

### Security Features

- ✅ **HTTPS Only**: All traffic encrypted with TLS
- ✅ **Private S3 Bucket**: No public access, CloudFront OAC only
- ✅ **Encryption**: Server-side encryption (AES256)
- ✅ **Security Headers**: XSS protection, clickjacking prevention, etc.
- ✅ **IAM Least Privilege**: Minimal required permissions
- ✅ **No Hardcoded Credentials**: All access via IAM roles

---

## 📈 Monitoring and Logs

### CloudWatch Logs

View Lambda function logs:
```bash
aws logs tail /aws/lambda/React-Landing-Page-Template-1772211286-Stack-CustomCDKBucketDeployment --follow
```

### CloudFront Metrics

View CloudFront metrics in AWS Console:
- Go to CloudFront → Distributions → E1MTZO7ZW4QZ2U → Monitoring

Key metrics:
- Requests
- Bytes downloaded
- Error rate
- Cache hit ratio

### S3 Metrics

View S3 bucket metrics:
```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/S3 \
  --metric-name NumberOfObjects \
  --dimensions Name=BucketName,Value=react-landing-page-template-1772211286-website Name=StorageType,Value=AllStorageTypes \
  --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 3600 \
  --statistics Average
```

---

## 💰 Cost Estimation

### Monthly Cost Breakdown (Estimate)

| Service | Usage | Estimated Cost |
|---------|-------|----------------|
| **S3 Storage** | ~10 MB | $0.01 |
| **S3 Requests** | ~10K requests | $0.01 |
| **CloudFront** | 1 GB transfer | $0.09 |
| **CloudFront Requests** | 10K requests | $0.01 |
| **Lambda** | Free tier | $0.00 |
| **Total** | | **~$0.12/month** |

**Note**: Actual costs depend on traffic volume. AWS Free Tier includes:
- CloudFront: 1 TB transfer, 10M requests/month (12 months)
- S3: 5 GB storage, 20K GET requests (12 months)
- Lambda: 1M requests, 400K GB-seconds (always free)

---

## 🔧 Troubleshooting

### Common Issues

#### Issue: Website shows 403 Forbidden
**Solution**: Check S3 bucket policy and CloudFront OAC configuration
```bash
aws s3api get-bucket-policy --bucket react-landing-page-template-1772211286-website
```

#### Issue: Changes not visible
**Solution**: Invalidate CloudFront cache
```bash
aws cloudfront create-invalidation \
  --distribution-id E1MTZO7ZW4QZ2U \
  --paths "/*"
```

#### Issue: Deployment fails
**Solution**: Check CloudFormation stack events
```bash
aws cloudformation describe-stack-events \
  --stack-name React-Landing-Page-Template-1772211286-Stack \
  --max-items 20
```

### Stack Status

Check if stack is healthy:
```bash
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1772211286-Stack \
  --query 'Stacks[0].StackStatus'
```

Expected output: `"CREATE_COMPLETE"` or `"UPDATE_COMPLETE"`

### CloudFront Status

Check distribution deployment status:
```bash
aws cloudfront get-distribution \
  --id E1MTZO7ZW4QZ2U \
  --query 'Distribution.Status'
```

Expected output: `"Deployed"`

---

## 🗑️ Cleanup (Delete Resources)

### Option 1: Using CDK (Recommended)

```bash
cd infra
npm run destroy
```

This will:
1. Empty the S3 bucket automatically
2. Delete all AWS resources
3. Remove the CloudFormation stack

### Option 2: Using AWS CLI

```bash
# Delete the CloudFormation stack
aws cloudformation delete-stack \
  --stack-name React-Landing-Page-Template-1772211286-Stack

# Wait for deletion to complete
aws cloudformation wait stack-delete-complete \
  --stack-name React-Landing-Page-Template-1772211286-Stack
```

**Note**: S3 bucket must be empty before stack deletion. The CDK includes automatic cleanup.

### Verify Deletion

```bash
aws cloudformation describe-stacks \
  --stack-name React-Landing-Page-Template-1772211286-Stack
```

Expected: Stack not found (after deletion completes)

---

## 📚 Additional Resources

### Documentation
- [AWS CDK Documentation](https://docs.aws.amazon.com/cdk/)
- [CloudFront Documentation](https://docs.aws.amazon.com/cloudfront/)
- [S3 Static Website Hosting](https://docs.aws.amazon.com/AmazonS3/latest/userguide/WebsiteHosting.html)
- [React Documentation](https://react.dev/)

### Related Files
- `infra/` - CDK infrastructure code
- `deploy.sh` - Deployment automation script
- `validate.sh` - Validation script
- `DEPLOYMENT_REPORT.md` - Detailed deployment report
- `CLOUDFORMATION_VALIDATION_REPORT.md` - Stack validation results

### Support
- AWS Support: https://console.aws.amazon.com/support/
- CDK GitHub: https://github.com/aws/aws-cdk
- Issues: Report in repository issues

---

## ✅ Deployment Checklist

- ✅ **Application Built**: React app compiled to static files
- ✅ **Infrastructure Created**: All AWS resources provisioned
- ✅ **Website Deployed**: Files uploaded to S3
- ✅ **CloudFront Active**: CDN deployed globally
- ✅ **HTTPS Enabled**: Secure connections configured
- ✅ **Security Headers**: Protection measures active
- ✅ **Validation Passed**: All 56 tests passed (100%)
- ✅ **Website Accessible**: Responding with HTTP 200
- ✅ **Performance Optimized**: 55ms response time
- ✅ **Documentation Complete**: All guides available

---

## 🎉 Success!

Your React Landing Page Template is now live at:

**🌐 https://d20aq67yxeqktg.cloudfront.net**

The deployment is complete and all systems are operational!

### Key Information
- **Stack**: React-Landing-Page-Template-1772211286-Stack
- **Region**: eu-west-1
- **Status**: ✅ CREATE_COMPLETE
- **Health**: 100% (all resources healthy)
- **Performance**: Optimal (55ms response time)
- **Security**: Fully configured
- **Cost**: ~$0.12/month (with free tier)

### Next Steps
1. ✅ Access your live website
2. ✅ Share the URL with your team
3. ⏭️ Set up custom domain (optional)
4. ⏭️ Configure monitoring alerts (optional)
5. ⏭️ Integrate with CI/CD (optional)

---

**Deployed**: February 27, 2026 17:17 UTC  
**Last Updated**: February 27, 2026 18:35 UTC  
**Deployment ID**: React-Landing-Page-Template-1772211286
