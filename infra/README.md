# CDK Infrastructure for React Landing Page

This directory contains AWS CDK infrastructure code for deploying the React Landing Page application.

## Overview

The infrastructure consists of:
- **S3 Bucket**: Stores static website files
- **CloudFront Distribution**: Provides global CDN with caching
- **CloudFront Function**: Handles SPA URL rewriting
- **Origin Access Control**: Secures S3 bucket access
- **Security Headers**: Implements best practices for web security

## Prerequisites

- AWS CLI configured with valid credentials
- AWS CDK CLI installed (`npm install -g aws-cdk`)
- Node.js 18+ and npm
- Built React application in `../build/` directory

## Project Structure

```
infra/
├── bin/
│   └── infra.ts          # CDK app entry point
├── lib/
│   ├── frontend-stack.ts # Main stack definition
│   └── infra-stack.ts    # Original template (unused)
├── test/
│   └── infra.test.ts     # Unit tests
├── cdk.json              # CDK configuration
├── package.json          # Dependencies
├── tsconfig.json         # TypeScript config
├── STACK_SUMMARY.md      # Detailed stack documentation
└── README.md             # This file
```

## Installation

Install dependencies:

```bash
npm install
```

## Available Commands

### Build TypeScript
```bash
npm run build
```

### Watch Mode (auto-compile)
```bash
npm run watch
```

### Run Tests
```bash
npm test
```

### Synthesize CloudFormation Template
```bash
npx cdk synth
```

### View Stack Differences
```bash
npx cdk diff
```

### Deploy Stack
```bash
npx cdk deploy
```

### Destroy Stack
```bash
npx cdk destroy
```

### List All Stacks
```bash
npx cdk ls
```

## Deployment Process

1. **Build the React Application**
   ```bash
   cd ..
   yarn build
   ```

2. **Synthesize the CDK Stack**
   ```bash
   cd infra
   npm run build
   npx cdk synth
   ```

3. **Bootstrap CDK (first time only)**
   ```bash
   npx cdk bootstrap
   ```

4. **Deploy the Stack**
   ```bash
   npx cdk deploy --require-approval never
   ```

5. **Access the Application**
   After deployment, the CloudFront URL will be displayed in the outputs.

## Stack Configuration

### Deployment ID
The stack uses a unique deployment ID to avoid conflicts:
```
React-Landing-Page-Template-1772211286
```

### Stack Name
```
React-Landing-Page-Template-1772211286-Stack
```

### Resource Naming
All AWS resources are prefixed with the deployment ID to ensure uniqueness.

## Outputs

After deployment, the following outputs are available:

- **DistributionUrl**: CloudFront distribution URL (https://...)
- **BucketName**: S3 bucket name
- **DistributionId**: CloudFront distribution ID
- **DeploymentId**: Unique deployment identifier
- **BuildOutputPath**: Path to build directory

## Security Features

- ✅ Private S3 bucket (no public access)
- ✅ HTTPS-only via CloudFront
- ✅ Origin Access Control (OAC) with SigV4 signing
- ✅ Security headers (HSTS, XSS protection, etc.)
- ✅ S3 encryption at rest
- ✅ SSL/TLS enforcement

## SPA Routing

The stack is configured to support Single Page Applications:

- CloudFront Function rewrites paths without extensions to `/index.html`
- Custom error responses (403/404) return `/index.html`
- React Router and client-side navigation work seamlessly

## Cost Considerations

- CloudFront price class limited to North America and Europe
- Optimized caching reduces S3 requests
- CloudFront Functions used instead of Lambda@Edge (lower cost)
- Auto-deletion of resources on stack destruction

## Environment Variables

The stack uses AWS CDK environment variables:
- `CDK_DEFAULT_ACCOUNT`: AWS account ID
- `CDK_DEFAULT_REGION`: AWS region

## Troubleshooting

### Build directory not found
Ensure you've built the React app:
```bash
cd .. && yarn build
```

### CDK bootstrap required
First-time CDK users need to bootstrap:
```bash
npx cdk bootstrap aws://ACCOUNT-ID/REGION
```

### Permission errors
Verify your AWS credentials have sufficient permissions:
```bash
aws sts get-caller-identity
```

## Clean Up

To remove all resources:

```bash
npx cdk destroy
```

This will:
- Delete the CloudFront distribution
- Empty and delete the S3 bucket
- Remove all associated resources
- Delete the CloudFormation stack

## Additional Resources

- [AWS CDK Documentation](https://docs.aws.amazon.com/cdk/)
- [CloudFront Documentation](https://docs.aws.amazon.com/cloudfront/)
- [S3 Documentation](https://docs.aws.amazon.com/s3/)
- [Stack Summary](./STACK_SUMMARY.md) - Detailed resource documentation

## Support

For issues related to:
- CDK infrastructure: Check `STACK_SUMMARY.md`
- Application build: Check `../README.md`
- AWS services: Consult AWS documentation
