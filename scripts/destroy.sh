#!/bin/bash

#############################################
# Destroy Deployment Script
# Removes all AWS resources
#############################################

set -e

# Colors for output
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

DEPLOYMENT_ID="${DEPLOYMENT_ID:-React-Landing-Page-Template-1772382836}"
STACK_NAME="${DEPLOYMENT_ID}-Stack"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INFRA_DIR="${REPO_ROOT}/infra"

echo -e "${RED}========================================${NC}"
echo -e "${RED}WARNING: Destroy Deployment${NC}"
echo -e "${RED}========================================${NC}"
echo ""
echo -e "${YELLOW}This will permanently delete:${NC}"
echo "  - CloudFront Distribution"
echo "  - S3 Bucket and all contents"
echo "  - All CloudFormation resources"
echo ""
echo "Stack: ${STACK_NAME}"
echo ""
read -p "Are you sure? Type 'yes' to confirm: " confirm

if [ "$confirm" != "yes" ]; then
    echo "Aborted."
    exit 0
fi

echo ""
echo -e "${BLUE}[INFO]${NC} Destroying stack (this may take 10-15 minutes)..."

cd "${INFRA_DIR}"
export DEPLOYMENT_ID="${DEPLOYMENT_ID}"
npx cdk destroy --force

echo ""
echo -e "${BLUE}[SUCCESS]${NC} All resources destroyed."
