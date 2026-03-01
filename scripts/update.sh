#!/bin/bash

#############################################
# Update Deployment Script
# Rebuilds and redeploys without recreating infrastructure
#############################################

set -e

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

DEPLOYMENT_ID="${DEPLOYMENT_ID:-React-Landing-Page-Template-1772382836}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="${REPO_ROOT}/build"

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Quick Update Deployment${NC}"
echo -e "${BLUE}========================================${NC}"

# Build React app
log_info "Building React application..."
cd "${REPO_ROOT}"
npm run build

# Get bucket name from outputs
if [ ! -f "cdk-outputs.json" ]; then
    echo "Error: cdk-outputs.json not found. Run full deployment first."
    exit 1
fi

bucket_name=$(cat cdk-outputs.json | grep -o '"BucketName": "[^"]*"' | cut -d'"' -f4)
distribution_id=$(cat cdk-outputs.json | grep -o '"DistributionId": "[^"]*"' | cut -d'"' -f4)

# Upload to S3
log_info "Uploading to S3: ${bucket_name}..."
aws s3 sync "${BUILD_DIR}/" "s3://${bucket_name}/" \
    --delete \
    --cache-control "public, max-age=31536000, immutable" \
    --exclude "*.html" \
    --exclude "asset-manifest.json"

aws s3 sync "${BUILD_DIR}/" "s3://${bucket_name}/" \
    --exclude "*" \
    --include "*.html" \
    --cache-control "public, max-age=0, must-revalidate"

# Invalidate CloudFront
log_info "Invalidating CloudFront cache: ${distribution_id}..."
aws cloudfront create-invalidation \
    --distribution-id "${distribution_id}" \
    --paths "/*" \
    --query 'Invalidation.Id' \
    --output text

log_success "Update complete! Changes will be live in 1-5 minutes."

cloudfront_url=$(cat cdk-outputs.json | grep -o '"CloudFrontURL": "[^"]*"' | cut -d'"' -f4)
echo ""
echo -e "${GREEN}🌐 Application URL:${NC} ${cloudfront_url}"
