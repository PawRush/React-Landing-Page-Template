#!/bin/bash

################################################################################
# Frontend Destroy Script
# 
# This script destroys the AWS infrastructure created by deploy.sh
# WARNING: This will delete all resources including the S3 bucket and CloudFront
#
# Deployment ID: React-Landing-Page-Template-1772189649
################################################################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuration
DEPLOYMENT_ID="${DEPLOYMENT_ID:-React-Landing-Page-Template-1772189649}"
STACK_NAME="${DEPLOYMENT_ID}-stack"
INFRA_DIR="infra"

# Script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$( cd "$SCRIPT_DIR/.." && pwd )"

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo ""
    echo "================================================================"
    echo "  $1"
    echo "================================================================"
    echo ""
}

main() {
    print_header "AWS Frontend Destroy Script"
    
    log_warning "This will destroy the following resources:"
    echo "  - CloudFormation Stack: $STACK_NAME"
    echo "  - S3 Bucket and all contents"
    echo "  - CloudFront Distribution"
    echo "  - All associated resources"
    echo ""
    
    read -p "Are you sure you want to proceed? (yes/no): " CONFIRM
    
    if [ "$CONFIRM" != "yes" ]; then
        log_info "Destroy cancelled"
        exit 0
    fi
    
    log_warning "Destroying infrastructure..."
    
    cd "$PROJECT_ROOT/$INFRA_DIR"
    
    # Destroy stack
    DEPLOYMENT_ID="$DEPLOYMENT_ID" npx cdk destroy --force
    
    log_success "Infrastructure destroyed successfully"
    
    # Clean up outputs file
    if [ -f "outputs.json" ]; then
        rm outputs.json
        log_info "Cleaned up outputs.json"
    fi
    
    cd "$PROJECT_ROOT"
    
    echo ""
    log_success "🗑️  Deployment destroyed: $DEPLOYMENT_ID"
}

main "$@"
