#!/bin/bash

################################################################################
# Destroy Script for React Landing Page Template
# 
# This script removes all AWS resources created by the CDK stack
# 
# Deployment ID: React-Landing-Page-Template-1772211286
# Stack Name: React-Landing-Page-Template-1772211286-Stack
################################################################################

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'
BOLD='\033[1m'

# Configuration
DEPLOYMENT_ID="React-Landing-Page-Template-1772211286"
STACK_NAME="${DEPLOYMENT_ID}-Stack"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INFRA_DIR="${REPO_ROOT}/infra"

print_header() {
    echo -e "\n${BOLD}${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BOLD}$1${NC}"
    echo -e "${BOLD}${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1" >&2
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

# Print warning banner
print_header "⚠️  DESTROY AWS RESOURCES"

echo -e "${BOLD}${RED}WARNING: This will DELETE all AWS resources!${NC}\n"
echo "Stack to be destroyed: ${STACK_NAME}"
echo "Resources that will be deleted:"
echo "  - S3 Bucket (react-landing-page-template-1772211286-website)"
echo "  - CloudFront Distribution"
echo "  - CloudFront Function"
echo "  - Origin Access Control"
echo "  - Security Headers Policy"
echo "  - All associated IAM roles and policies"
echo ""

# Confirmation prompt
read -p "Are you sure you want to destroy these resources? (yes/no): " confirm

if [[ "${confirm}" != "yes" ]]; then
    print_info "Destruction cancelled"
    exit 0
fi

# Double confirmation
echo ""
print_warning "Last chance to abort!"
read -p "Type 'DESTROY' to confirm: " final_confirm

if [[ "${final_confirm}" != "DESTROY" ]]; then
    print_info "Destruction cancelled"
    exit 0
fi

echo ""
print_info "Destroying stack: ${STACK_NAME}"
print_info "This may take 5-10 minutes..."

cd "${INFRA_DIR}"

# Destroy the stack
if npx cdk destroy --force; then
    echo ""
    print_success "Stack destroyed successfully"
    print_info "All AWS resources have been removed"
else
    echo ""
    print_error "Stack destruction failed"
    print_info "Check AWS Console for manual cleanup if needed"
    exit 1
fi

echo ""
print_header "✓ CLEANUP COMPLETE"
echo ""

