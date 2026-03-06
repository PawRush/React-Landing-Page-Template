#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack';

const app = new cdk.App();

new FrontendStack(app, 'React-Landing-Page-Template-1772798486', {
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region:  process.env.CDK_DEFAULT_REGION || 'us-east-1',
  },
  description: 'React Landing Page Template — S3 + CloudFront deployment (1772798486)',
  stackName: 'React-Landing-Page-Template-1772798486',
});
