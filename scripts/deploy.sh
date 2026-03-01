#!/bin/bash

#############################################
# Frontend Deployment Script
# Deploys React app to AWS S3 + CloudFront
#############################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Deployment configuration
DEPLOYMENT_ID="${DEPLOYMENT_ID:-React-Landing-Page-Template-1772382836}"
STACK_NAME="${DEPLOYMENT_ID}-Stack"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INFRA_DIR="${REPO_ROOT}/infra"
BUILD_DIR="${REPO_ROOT}/build"

# Logging functions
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

log_section() {
    echo ""
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

# Check prerequisites
check_prerequisites() {
    log_section "Checking Prerequisites"
    
    local missing_tools=()
    
    # Check Node.js
    if ! command -v node &> /dev/null; then
        missing_tools+=("node")
    else
        log_info "Node.js: $(node --version)"
    fi
    
    # Check npm
    if ! command -v npm &> /dev/null; then
        missing_tools+=("npm")
    else
        log_info "npm: $(npm --version)"
    fi
    
    # Check AWS CLI
    if ! command -v aws &> /dev/null; then
        missing_tools+=("aws-cli")
    else
        log_info "AWS CLI: $(aws --version 2>&1 | head -n1)"
    fi
    
    # Check CDK
    if ! command -v cdk &> /dev/null; then
        log_warning "AWS CDK not found globally. Will use npx cdk."
    else
        log_info "AWS CDK: $(cdk --version 2>&1 | head -n1)"
    fi
    
    if [ ${#missing_tools[@]} -ne 0 ]; then
        log_error "Missing required tools: ${missing_tools[*]}"
        exit 1
    fi
    
    # Check AWS credentials
    if ! aws sts get-caller-identity &> /dev/null; then
        log_error "AWS credentials not configured. Run 'aws configure' first."
        exit 1
    fi
    
    local aws_account=$(aws sts get-caller-identity --query Account --output text)
    local aws_region=$(aws configure get region)
    log_info "AWS Account: ${aws_account}"
    log_info "AWS Region: ${aws_region:-us-east-1 (default)}"
    
    log_success "All prerequisites met"
}

# Install frontend dependencies
install_frontend_deps() {
    log_section "Installing Frontend Dependencies"
    
    cd "${REPO_ROOT}"
    
    if [ ! -d "node_modules" ]; then
        log_info "Installing npm packages..."
        npm install
        log_success "Frontend dependencies installed"
    else
        log_info "node_modules exists, skipping installation"
    fi
}

# Build React application
build_frontend() {
    log_section "Building React Application"
    
    cd "${REPO_ROOT}"
    
    # Clean previous build
    if [ -d "${BUILD_DIR}" ]; then
        log_info "Cleaning previous build..."
        rm -rf "${BUILD_DIR}"
    fi
    
    log_info "Running npm build..."
    npm run build
    
    if [ ! -d "${BUILD_DIR}" ]; then
        log_error "Build directory not found after build"
        exit 1
    fi
    
    local file_count=$(find "${BUILD_DIR}" -type f | wc -l | tr -d ' ')
    local build_size=$(du -sh "${BUILD_DIR}" | cut -f1)
    
    log_success "React app built successfully"
    log_info "Build output: ${BUILD_DIR}"
    log_info "Files: ${file_count}"
    log_info "Size: ${build_size}"
}

# Install CDK dependencies
install_cdk_deps() {
    log_section "Installing CDK Dependencies"
    
    cd "${INFRA_DIR}"
    
    if [ ! -d "node_modules" ]; then
        log_info "Installing CDK npm packages..."
        npm install
        log_success "CDK dependencies installed"
    else
        log_info "CDK node_modules exists, skipping installation"
    fi
}

# Build CDK TypeScript
build_cdk() {
    log_section "Building CDK Infrastructure"
    
    cd "${INFRA_DIR}"
    
    log_info "Compiling TypeScript..."
    npm run build
    
    log_success "CDK infrastructure built"
}

# Bootstrap CDK (if needed)
bootstrap_cdk() {
    log_section "CDK Bootstrap Check"
    
    cd "${INFRA_DIR}"
    
    local aws_account=$(aws sts get-caller-identity --query Account --output text)
    local aws_region=$(aws configure get region)
    aws_region=${aws_region:-us-east-1}
    
    log_info "Checking CDK bootstrap status..."
    
    # Check if bootstrap stack exists
    if aws cloudformation describe-stacks --stack-name CDKToolkit --region "${aws_region}" &> /dev/null; then
        log_info "CDK already bootstrapped in ${aws_region}"
    else
        log_warning "CDK not bootstrapped. Bootstrapping now..."
        npx cdk bootstrap "aws://${aws_account}/${aws_region}"
        log_success "CDK bootstrapped successfully"
    fi
}

# Synthesize CDK stack
synthesize_stack() {
    log_section "Synthesizing CDK Stack"
    
    cd "${INFRA_DIR}"
    
    log_info "Running cdk synth..."
    npx cdk synth --quiet
    
    log_success "CloudFormation template synthesized"
}

# Deploy CDK stack
deploy_stack() {
    log_section "Deploying CDK Stack"
    
    cd "${INFRA_DIR}"
    
    log_info "Stack name: ${STACK_NAME}"
    log_info "Deployment ID: ${DEPLOYMENT_ID}"
    log_info "Deploying infrastructure (this may take 10-15 minutes)..."
    
    export DEPLOYMENT_ID="${DEPLOYMENT_ID}"
    
    npx cdk deploy --require-approval never --outputs-file "${REPO_ROOT}/cdk-outputs.json"
    
    log_success "CDK stack deployed successfully"
}

# Upload files to S3
upload_to_s3() {
    log_section "Uploading Build Files to S3"
    
    cd "${REPO_ROOT}"
    
    # Read bucket name from CDK outputs
    if [ ! -f "cdk-outputs.json" ]; then
        log_error "CDK outputs file not found. Stack may not be deployed."
        exit 1
    fi
    
    local bucket_name=$(cat cdk-outputs.json | grep -o '"BucketName": "[^"]*"' | cut -d'"' -f4)
    
    if [ -z "${bucket_name}" ]; then
        log_error "Could not determine S3 bucket name from CDK outputs"
        exit 1
    fi
    
    log_info "S3 Bucket: ${bucket_name}"
    log_info "Uploading files from ${BUILD_DIR}..."
    
    aws s3 sync "${BUILD_DIR}/" "s3://${bucket_name}/" \
        --delete \
        --cache-control "public, max-age=31536000, immutable" \
        --exclude "*.html" \
        --exclude "asset-manifest.json"
    
    # Upload HTML files with no-cache
    aws s3 sync "${BUILD_DIR}/" "s3://${bucket_name}/" \
        --exclude "*" \
        --include "*.html" \
        --cache-control "public, max-age=0, must-revalidate"
    
    # Upload asset manifest with no-cache
    if [ -f "${BUILD_DIR}/asset-manifest.json" ]; then
        aws s3 cp "${BUILD_DIR}/asset-manifest.json" "s3://${bucket_name}/asset-manifest.json" \
            --cache-control "public, max-age=0, must-revalidate"
    fi
    
    log_success "Files uploaded to S3"
}

# Invalidate CloudFront cache
invalidate_cloudfront() {
    log_section "Invalidating CloudFront Cache"
    
    cd "${REPO_ROOT}"
    
    # Read distribution ID from CDK outputs
    local distribution_id=$(cat cdk-outputs.json | grep -o '"DistributionId": "[^"]*"' | cut -d'"' -f4)
    
    if [ -z "${distribution_id}" ]; then
        log_error "Could not determine CloudFront distribution ID from CDK outputs"
        exit 1
    fi
    
    log_info "Distribution ID: ${distribution_id}"
    log_info "Creating invalidation for all paths..."
    
    local invalidation_id=$(aws cloudfront create-invalidation \
        --distribution-id "${distribution_id}" \
        --paths "/*" \
        --query 'Invalidation.Id' \
        --output text)
    
    log_info "Invalidation ID: ${invalidation_id}"
    log_success "Cache invalidation created (may take 1-5 minutes to complete)"
}

# Display deployment results
show_results() {
    log_section "Deployment Complete!"
    
    cd "${REPO_ROOT}"
    
    if [ -f "cdk-outputs.json" ]; then
        local cloudfront_url=$(cat cdk-outputs.json | grep -o '"CloudFrontURL": "[^"]*"' | cut -d'"' -f4)
        local distribution_id=$(cat cdk-outputs.json | grep -o '"DistributionId": "[^"]*"' | cut -d'"' -f4)
        local bucket_name=$(cat cdk-outputs.json | grep -o '"BucketName": "[^"]*"' | cut -d'"' -f4)
        
        echo ""
        log_success "Your application is now deployed!"
        echo ""
        echo -e "${GREEN}🌐 Application URL:${NC}"
        echo -e "   ${cloudfront_url}"
        echo ""
        echo -e "${BLUE}📦 Resources:${NC}"
        echo -e "   Stack Name:       ${STACK_NAME}"
        echo -e "   S3 Bucket:        ${bucket_name}"
        echo -e "   Distribution ID:  ${distribution_id}"
        echo -e "   Deployment ID:    ${DEPLOYMENT_ID}"
        echo ""
        echo -e "${YELLOW}⏱️  Note:${NC} CloudFront propagation may take a few minutes."
        echo ""
    else
        log_warning "CDK outputs file not found. Stack may not be fully deployed."
    fi
}

# Main deployment flow
main() {
    log_section "Starting Deployment Process"
    log_info "Deployment ID: ${DEPLOYMENT_ID}"
    log_info "Repository: ${REPO_ROOT}"
    
    check_prerequisites
    install_frontend_deps
    build_frontend
    install_cdk_deps
    build_cdk
    bootstrap_cdk
    synthesize_stack
    deploy_stack
    upload_to_s3
    invalidate_cloudfront
    show_results
    
    log_success "Deployment completed successfully! 🚀"
}

# Run main function
main "$@"
