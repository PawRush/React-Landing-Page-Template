#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack';

const app = new cdk.App();

new FrontendStack(app, 'React-Landing-Page-Template-1772802500', {
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT || '002255676568',
    region:  process.env.CDK_DEFAULT_REGION  || 'us-east-1',
  },
  description: 'S3 + CloudFront static hosting for React Landing Page Template (deployment 1772802500)',
  tags: {
    DeploymentId: 'React-Landing-Page-Template-1772802500',
    Framework:    'create-react-app',
    ManagedBy:    'aws-cdk',
  },
});
