#!/usr/bin/env node
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack';
import * as path from 'path';

const app = new cdk.App();

// Deployment configuration
const deploymentId = 'React-Landing-Page-Template-1772211286';
const buildOutputPath = path.join(__dirname, '../../build');

// Create the frontend stack with deployment ID
new FrontendStack(app, `${deploymentId}-Stack`, {
  deploymentId: deploymentId,
  buildOutputPath: buildOutputPath,
  
  // Use environment from AWS CLI configuration
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION,
  },
  
  description: `Frontend infrastructure for ${deploymentId} - React Landing Page`,
  
  tags: {
    Project: 'React-Landing-Page-Template',
    DeploymentId: deploymentId,
    Framework: 'Create-React-App',
    ManagedBy: 'AWS-CDK',
  },
});

app.synth();
