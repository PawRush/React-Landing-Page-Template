# Quick Start Guide

## 🚀 Deploy in 3 Steps

### Step 1: Build the React App
```bash
cd /tmp/deployment-agent-repos/React-Landing-Page-Template
yarn install
yarn build
```

### Step 2: Bootstrap CDK (First Time Only)
```bash
cd infra
npm install
npx cdk bootstrap
```

### Step 3: Deploy
```bash
npx cdk deploy --require-approval never
```

## 📋 Stack Outputs

After deployment, you'll see:

```
Outputs:
React-Landing-Page-Template-1772211286-Stack.DistributionUrl = https://d1234567890.cloudfront.net
React-Landing-Page-Template-1772211286-Stack.BucketName = react-landing-page-template-1772211286-website
React-Landing-Page-Template-1772211286-Stack.DistributionId = E1234567890ABC
```

## 🌐 Access Your Application

Open the **DistributionUrl** in your browser:
```
https://d1234567890.cloudfront.net
```

## 🔄 Update Deployment

When you make changes to the React app:

```bash
# 1. Rebuild
cd /tmp/deployment-agent-repos/React-Landing-Page-Template
yarn build

# 2. Redeploy
cd infra
npx cdk deploy
```

CloudFront cache will be automatically invalidated.

## 🗑️ Clean Up

Remove all resources:

```bash
cd infra
npx cdk destroy
```

## ⚡ Common Commands

| Command | Description |
|---------|-------------|
| `npm run build` | Compile TypeScript |
| `npx cdk synth` | Generate CloudFormation template |
| `npx cdk diff` | Show changes to be deployed |
| `npx cdk deploy` | Deploy stack |
| `npx cdk destroy` | Delete stack |
| `npx cdk ls` | List stacks |

## 🐛 Troubleshooting

### Error: "Cannot find asset at .../build"
**Solution**: Build the React app first
```bash
cd .. && yarn build
```

### Error: "Need to perform AWS calls for account..."
**Solution**: Bootstrap CDK
```bash
npx cdk bootstrap
```

### Error: "Unable to resolve AWS account"
**Solution**: Configure AWS credentials
```bash
aws configure
# or
export AWS_PROFILE=your-profile
```

## 📊 Verify Deployment

1. **Check CloudFront URL**: Open in browser
2. **Test SPA routing**: Navigate to `/about` or other routes
3. **Check security headers**: Use browser DevTools → Network tab
4. **Verify HTTPS**: Ensure HTTP redirects to HTTPS

## ⏱️ Deployment Time

- **First deployment**: ~8-12 minutes
  - CloudFront distribution creation: ~5-8 minutes
  - S3 bucket + assets upload: ~2-3 minutes
  - DNS propagation: ~1-2 minutes

- **Update deployment**: ~3-5 minutes
  - Asset upload: ~1-2 minutes
  - Cache invalidation: ~1-2 minutes
  - DNS propagation: ~30-60 seconds

## 💰 Estimated Costs

For a small traffic site (~1000 visitors/month):

- **S3 Storage**: ~$0.05/month
- **CloudFront**: ~$1-2/month
- **Data Transfer**: ~$0.50/month

**Total**: ~$2-3/month

## 🔐 Security Checklist

- ✅ S3 bucket is private (no public access)
- ✅ HTTPS-only (HTTP redirects)
- ✅ Security headers enabled
- ✅ Origin Access Control configured
- ✅ SSL/TLS enforced
- ✅ S3 encryption at rest

## 📚 Additional Resources

- [Full README](./README.md) - Comprehensive documentation
- [Stack Summary](./STACK_SUMMARY.md) - Detailed resource info
- [Architecture](./ARCHITECTURE.md) - System design diagrams

## 🆘 Need Help?

1. Check [AWS CDK Documentation](https://docs.aws.amazon.com/cdk/)
2. Review CloudFormation events in AWS Console
3. Check CloudWatch Logs for errors
4. Verify AWS credentials and permissions
