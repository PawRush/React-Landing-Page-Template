#!/bin/bash

################################################################################
# Frontend Deployment Script
# 
# This script automates the deployment of a React application to AWS using:
# - S3 for static file hosting
# - CloudFront for global CDN distribution
# - AWS CDK for infrastructure as code
#
# Deployment ID: React-Landing-Page-Template-1772189649
################################################################################

set -e  # Exit on error
set -o pipefail  # Catch errors in pipes

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Deployment Configuration
DEPLOYMENT_ID="${DEPLOYMENT_ID:-React-Landing-Page-Template-1772189649}"
STACK_NAME="${DEPLOYMENT_ID}-stack"
BUILD_DIR="build"
INFRA_DIR="infra"

# Script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$( cd "$SCRIPT_DIR/.." && pwd )"

################################################################################
# Helper Functions
################################################################################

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

check_command() {
    if ! command -v $1 &> /dev/null; then
        log_error "$1 is not installed. Please install it first."
        exit 1
    fi
}

################################################################################
# Pre-flight Checks
################################################################################

preflight_checks() {
    print_header "Pre-flight Checks"
    
    log_info "Checking required tools..."
    
    # Check Node.js
    if check_command node; then
        NODE_VERSION=$(node --version)
        log_success "Node.js: $NODE_VERSION"
    fi
    
    # Check npm/yarn
    if command -v yarn &> /dev/null; then
        YARN_VERSION=$(yarn --version)
        log_success "Yarn: $YARN_VERSION"
        PACKAGE_MANAGER="yarn"
    elif command -v npm &> /dev/null; then
        NPM_VERSION=$(npm --version)
        log_success "npm: $NPM_VERSION"
        PACKAGE_MANAGER="npm"
    else
        log_error "Neither npm nor yarn found"
        exit 1
    fi
    
    # Check AWS CLI
    if check_command aws; then
        AWS_VERSION=$(aws --version 2>&1 | cut -d' ' -f1)
        log_success "AWS CLI: $AWS_VERSION"
    fi
    
    # Check CDK
    if check_command cdk; then
        CDK_VERSION=$(cdk --version)
        log_success "AWS CDK: $CDK_VERSION"
    fi
    
    # Check AWS credentials
    log_info "Checking AWS credentials..."
    if aws sts get-caller-identity &> /dev/null; then
        AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
        AWS_REGION=$(aws configure get region || echo "us-east-1")
        log_success "AWS Account: $AWS_ACCOUNT"
        log_success "AWS Region: $AWS_REGION"
    else
        log_error "AWS credentials not configured"
        exit 1
    fi
    
    # Check if in correct directory
    if [ ! -f "$PROJECT_ROOT/package.json" ]; then
        log_error "package.json not found. Are you in the correct directory?"
        exit 1
    fi
    
    log_success "All pre-flight checks passed!"
}

################################################################################
# Install Dependencies
################################################################################

install_dependencies() {
    print_header "Phase 1: Installing Dependencies"
    
    cd "$PROJECT_ROOT"
    
    log_info "Installing frontend dependencies..."
    if [ "$PACKAGE_MANAGER" = "yarn" ]; then
        yarn install --frozen-lockfile
    else
        npm ci
    fi
    log_success "Frontend dependencies installed"
    
    log_info "Installing CDK dependencies..."
    cd "$PROJECT_ROOT/$INFRA_DIR"
    npm install
    log_success "CDK dependencies installed"
    
    cd "$PROJECT_ROOT"
}

################################################################################
# Build Application
################################################################################

build_application() {
    print_header "Phase 2: Building Application"
    
    cd "$PROJECT_ROOT"
    
    # Clean previous build
    if [ -d "$BUILD_DIR" ]; then
        log_info "Cleaning previous build..."
        rm -rf "$BUILD_DIR"
    fi
    
    log_info "Building React application..."
    if [ "$PACKAGE_MANAGER" = "yarn" ]; then
        yarn build
    else
        npm run build
    fi
    
    # Verify build output
    if [ ! -d "$BUILD_DIR" ]; then
        log_error "Build directory not found after build"
        exit 1
    fi
    
    # Check build size
    BUILD_SIZE=$(du -sh "$BUILD_DIR" | cut -f1)
    log_success "Build completed successfully (Size: $BUILD_SIZE)"
    
    # List build contents
    log_info "Build contents:"
    ls -lh "$BUILD_DIR"
}

################################################################################
# CDK Bootstrap (if needed)
################################################################################

cdk_bootstrap() {
    print_header "Phase 3: CDK Bootstrap"
    
    cd "$PROJECT_ROOT/$INFRA_DIR"
    
    log_info "Checking if CDK bootstrap is needed..."
    
    # Check if CDK is already bootstrapped
    BOOTSTRAP_STACK="CDKToolkit"
    if aws cloudformation describe-stacks --stack-name "$BOOTSTRAP_STACK" &> /dev/null; then
        log_success "CDK already bootstrapped in this account/region"
    else
        log_warning "CDK not bootstrapped. Bootstrapping now..."
        npx cdk bootstrap
        log_success "CDK bootstrap completed"
    fi
    
    cd "$PROJECT_ROOT"
}

################################################################################
# Build CDK Infrastructure
################################################################################

build_cdk() {
    print_header "Phase 4: Building CDK Infrastructure"
    
    cd "$PROJECT_ROOT/$INFRA_DIR"
    
    log_info "Compiling TypeScript..."
    npm run build
    log_success "CDK infrastructure compiled"
    
    cd "$PROJECT_ROOT"
}

################################################################################
# Synthesize CDK Stack
################################################################################

synthesize_stack() {
    print_header "Phase 5: Synthesizing CloudFormation Template"
    
    cd "$PROJECT_ROOT/$INFRA_DIR"
    
    log_info "Synthesizing stack: $STACK_NAME"
    npx cdk synth
    log_success "CloudFormation template synthesized"
    
    cd "$PROJECT_ROOT"
}

################################################################################
# Deploy to AWS
################################################################################

deploy_to_aws() {
    print_header "Phase 6: Deploying to AWS"
    
    cd "$PROJECT_ROOT/$INFRA_DIR"
    
    log_info "Deploying stack: $STACK_NAME"
    log_warning "This may take 10-15 minutes for CloudFront distribution to propagate..."
    
    # Deploy with context
    DEPLOYMENT_ID="$DEPLOYMENT_ID" npx cdk deploy --require-approval never --outputs-file outputs.json
    
    log_success "Stack deployed successfully!"
    
    cd "$PROJECT_ROOT"
}

################################################################################
# Display Outputs
################################################################################

display_outputs() {
    print_header "Deployment Complete!"
    
    cd "$PROJECT_ROOT/$INFRA_DIR"
    
    if [ -f "outputs.json" ]; then
        log_info "Stack Outputs:"
        echo ""
        cat outputs.json | python3 -m json.tool 2>/dev/null || cat outputs.json
        echo ""
        
        # Extract CloudFront URL
        CLOUDFRONT_URL=$(cat outputs.json | python3 -c "import sys, json; data=json.load(sys.stdin); print([v for k,v in list(data.values())[0].items() if 'WebsiteURL' in k][0])" 2>/dev/null || echo "")
        
        if [ -n "$CLOUDFRONT_URL" ]; then
            echo ""
            log_success "🚀 Application URL: $CLOUDFRONT_URL"
            echo ""
            log_info "Note: CloudFront distribution may take 10-15 minutes to fully propagate globally"
        fi
    else
        log_warning "outputs.json not found"
    fi
    
    cd "$PROJECT_ROOT"
}

################################################################################
# Cleanup Function
################################################################################

cleanup() {
    log_info "Cleaning up temporary files..."
    cd "$PROJECT_ROOT"
}

################################################################################
# Main Execution
################################################################################

main() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║                                                                ║"
    echo "║           AWS Frontend Deployment Script                      ║"
    echo "║                                                                ║"
    echo "║  Deployment ID: React-Landing-Page-Template-1772189649        ║"
    echo "║                                                                ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    
    # Trap errors and cleanup
    trap cleanup EXIT
    
    # Start deployment
    START_TIME=$(date +%s)
    
    preflight_checks
    install_dependencies
    build_application
    cdk_bootstrap
    build_cdk
    synthesize_stack
    deploy_to_aws
    display_outputs
    
    # Calculate duration
    END_TIME=$(date +%s)
    DURATION=$((END_TIME - START_TIME))
    MINUTES=$((DURATION / 60))
    SECONDS=$((DURATION % 60))
    
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║                                                                ║"
    echo "║                  🎉 DEPLOYMENT SUCCESSFUL! 🎉                  ║"
    echo "║                                                                ║"
    echo "║  Total Duration: ${MINUTES}m ${SECONDS}s                                        ║"
    echo "║                                                                ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    
    log_info "Deployment ID: $DEPLOYMENT_ID"
    log_info "Stack Name: $STACK_NAME"
    log_info "Next steps:"
    echo "  1. Visit the CloudFront URL to test your application"
    echo "  2. Verify all routes work correctly"
    echo "  3. Check browser console for any errors"
    echo ""
}

# Run main function
main "$@"
