#!/usr/bin/env node
import 'source-map-support/register';
import * as cdk from 'aws-cdk-lib';
import { FrontendStack } from '../lib/frontend-stack';

const app = new cdk.App();

// Get deployment ID from context or environment variable
const deploymentId = app.node.tryGetContext('deploymentId') || 
                      process.env.DEPLOYMENT_ID || 
                      'React-Landing-Page-Template-1772382836';

new FrontendStack(app, `${deploymentId}-Stack`, {
  deploymentId: deploymentId,
  description: `Frontend infrastructure for ${deploymentId}`,
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION,
  },
});

app.synth();
