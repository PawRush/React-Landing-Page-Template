#!/usr/bin/env node
import 'source-map-support/register';
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack';
import * as path from 'path';

const app = new cdk.App();

// Get deployment ID from context or environment variable
const deploymentId = app.node.tryGetContext('deploymentId') || 
                     process.env.DEPLOYMENT_ID || 
                     'React-Landing-Page-Template-1772189649';

// Build path is relative to the repository root
const buildPath = path.join(__dirname, '../../build');

new FrontendStack(app, `${deploymentId}-stack`, {
  deploymentId: deploymentId,
  buildPath: buildPath,
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION,
  },
  description: `Frontend infrastructure for ${deploymentId}`,
});
