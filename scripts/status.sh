#!/bin/bash

#############################################
# Deployment Status Script
# Shows current deployment information
#############################################

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

DEPLOYMENT_ID="${DEPLOYMENT_ID:-React-Landing-Page-Template-1772382836}"
STACK_NAME="${DEPLOYMENT_ID}-Stack"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Deployment Status${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Check if outputs file exists
if [ -f "${REPO_ROOT}/cdk-outputs.json" ]; then
    cloudfront_url=$(cat "${REPO_ROOT}/cdk-outputs.json" | grep -o '"CloudFrontURL": "[^"]*"' | cut -d'"' -f4)
    distribution_id=$(cat "${REPO_ROOT}/cdk-outputs.json" | grep -o '"DistributionId": "[^"]*"' | cut -d'"' -f4)
    bucket_name=$(cat "${REPO_ROOT}/cdk-outputs.json" | grep -o '"BucketName": "[^"]*"' | cut -d'"' -f4)
    
    echo -e "${GREEN}✓ Deployment Active${NC}"
    echo ""
    echo "Deployment ID:    ${DEPLOYMENT_ID}"
    echo "Stack Name:       ${STACK_NAME}"
    echo ""
    echo -e "${BLUE}Resources:${NC}"
    echo "  S3 Bucket:        ${bucket_name}"
    echo "  Distribution ID:  ${distribution_id}"
    echo ""
    echo -e "${BLUE}Application URL:${NC}"
    echo "  ${cloudfront_url}"
    echo ""
    
    # Check stack status
    if command -v aws &> /dev/null; then
        local aws_region=$(aws configure get region)
        aws_region=${aws_region:-us-east-1}
        
        echo -e "${BLUE}CloudFormation Stack Status:${NC}"
        aws cloudformation describe-stacks \
            --stack-name "${STACK_NAME}" \
            --region "${aws_region}" \
            --query 'Stacks[0].StackStatus' \
            --output text 2>/dev/null || echo "  Unable to query stack status"
        echo ""
        
        # Check CloudFront status
        if [ ! -z "${distribution_id}" ]; then
            echo -e "${BLUE}CloudFront Distribution Status:${NC}"
            aws cloudfront get-distribution \
                --id "${distribution_id}" \
                --query 'Distribution.Status' \
                --output text 2>/dev/null || echo "  Unable to query distribution status"
            echo ""
        fi
    fi
else
    echo -e "${YELLOW}✗ No deployment found${NC}"
    echo ""
    echo "Run './scripts/deploy.sh' to deploy the application."
    echo ""
fi
