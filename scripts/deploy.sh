#!/bin/bash

################################################################################
# Deployment Script for React Landing Page Template
# 
# This script automates the complete deployment process:
# 1. Build the React application
# 2. Bootstrap AWS CDK (if needed)
# 3. Deploy the CDK stack to AWS
#
# Deployment ID: React-Landing-Page-Template-1772211286
# Stack Name: React-Landing-Page-Template-1772211286-Stack
################################################################################

set -e  # Exit on error
set -o pipefail  # Exit on pipe failure

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color
BOLD='\033[1m'

# Deployment configuration
DEPLOYMENT_ID="React-Landing-Page-Template-1772211286"
STACK_NAME="${DEPLOYMENT_ID}-Stack"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INFRA_DIR="${REPO_ROOT}/infra"
BUILD_DIR="${REPO_ROOT}/build"

# Flags
SKIP_BUILD=false
SKIP_BOOTSTRAP_CHECK=false
FORCE_BOOTSTRAP=false
NO_APPROVAL=false
VERBOSE=false

################################################################################
# Helper Functions
################################################################################

print_header() {
    echo -e "\n${BOLD}${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BOLD}${CYAN}$1${NC}"
    echo -e "${BOLD}${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1" >&2
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

print_step() {
    echo -e "\n${BOLD}${YELLOW}▶${NC} ${BOLD}$1${NC}"
}

print_substep() {
    echo -e "  ${CYAN}→${NC} $1"
}

################################################################################
# Usage Information
################################################################################

usage() {
    cat << USAGE
${BOLD}Deployment Script for React Landing Page Template${NC}

${BOLD}USAGE:${NC}
    $0 [OPTIONS]

${BOLD}OPTIONS:${NC}
    -h, --help              Show this help message
    -s, --skip-build        Skip the React build step
    -b, --force-bootstrap   Force CDK bootstrap even if already bootstrapped
    -n, --no-approval       Skip manual approval for deployment
    -v, --verbose           Enable verbose output
    --skip-bootstrap-check  Skip checking if bootstrap is needed

${BOLD}EXAMPLES:${NC}
    # Full deployment (build + deploy)
    $0

    # Deploy without rebuilding
    $0 --skip-build

    # Deploy without approval prompt
    $0 --no-approval

    # Force bootstrap and deploy
    $0 --force-bootstrap

    # Quick deploy (skip build, no approval)
    $0 -s -n

${BOLD}DEPLOYMENT INFO:${NC}
    Deployment ID:  ${DEPLOYMENT_ID}
    Stack Name:     ${STACK_NAME}
    Repository:     ${REPO_ROOT}
    Infra Dir:      ${INFRA_DIR}
    Build Dir:      ${BUILD_DIR}

${BOLD}ENVIRONMENT VARIABLES:${NC}
    AWS_PROFILE     AWS profile to use (optional)
    AWS_REGION      AWS region to deploy to (optional)
    CDK_DEFAULT_ACCOUNT  AWS account ID (auto-detected)
    CDK_DEFAULT_REGION   AWS region (auto-detected)

USAGE
    exit 0
}

################################################################################
# Parse Command Line Arguments
################################################################################

parse_args() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                usage
                ;;
            -s|--skip-build)
                SKIP_BUILD=true
                shift
                ;;
            -b|--force-bootstrap)
                FORCE_BOOTSTRAP=true
                shift
                ;;
            -n|--no-approval)
                NO_APPROVAL=true
                shift
                ;;
            -v|--verbose)
                VERBOSE=true
                shift
                ;;
            --skip-bootstrap-check)
                SKIP_BOOTSTRAP_CHECK=true
                shift
                ;;
            *)
                print_error "Unknown option: $1"
                echo "Use --help for usage information"
                exit 1
                ;;
        esac
    done
}

################################################################################
# Pre-flight Checks
################################################################################

check_prerequisites() {
    print_step "Checking prerequisites..."
    
    local all_good=true
    
    # Check Node.js
    if command -v node &> /dev/null; then
        local node_version=$(node --version)
        print_success "Node.js installed: ${node_version}"
    else
        print_error "Node.js is not installed"
        all_good=false
    fi
    
    # Check npm/yarn
    if command -v yarn &> /dev/null; then
        local yarn_version=$(yarn --version)
        print_success "Yarn installed: ${yarn_version}"
    elif command -v npm &> /dev/null; then
        local npm_version=$(npm --version)
        print_success "npm installed: ${npm_version}"
    else
        print_error "Neither npm nor yarn is installed"
        all_good=false
    fi
    
    # Check AWS CLI
    if command -v aws &> /dev/null; then
        local aws_version=$(aws --version 2>&1 | cut -d' ' -f1)
        print_success "AWS CLI installed: ${aws_version}"
    else
        print_error "AWS CLI is not installed"
        all_good=false
    fi
    
    # Check CDK
    if command -v cdk &> /dev/null; then
        local cdk_version=$(cdk --version 2>&1 | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
        print_success "AWS CDK installed: ${cdk_version}"
    else
        print_error "AWS CDK is not installed"
        print_info "Install with: npm install -g aws-cdk"
        all_good=false
    fi
    
    # Check AWS credentials
    if aws sts get-caller-identity &> /dev/null; then
        local account_id=$(aws sts get-caller-identity --query Account --output text)
        local aws_region=$(aws configure get region || echo "us-east-1")
        print_success "AWS credentials configured"
        print_substep "Account ID: ${account_id}"
        print_substep "Region: ${aws_region}"
    else
        print_error "AWS credentials are not configured"
        print_info "Run: aws configure"
        all_good=false
    fi
    
    # Check if infra directory exists
    if [[ -d "${INFRA_DIR}" ]]; then
        print_success "Infrastructure directory found: ${INFRA_DIR}"
    else
        print_error "Infrastructure directory not found: ${INFRA_DIR}"
        all_good=false
    fi
    
    if [[ "${all_good}" == false ]]; then
        print_error "Prerequisites check failed. Please fix the issues above."
        exit 1
    fi
    
    echo ""
}

################################################################################
# Build React Application
################################################################################

build_react_app() {
    if [[ "${SKIP_BUILD}" == true ]]; then
        print_step "Skipping React build (--skip-build flag set)"
        
        # Check if build directory exists
        if [[ -d "${BUILD_DIR}" ]]; then
            print_success "Using existing build directory: ${BUILD_DIR}"
        else
            print_error "Build directory does not exist: ${BUILD_DIR}"
            print_info "Remove --skip-build flag to build the application"
            exit 1
        fi
        return
    fi
    
    print_step "Building React application..."
    
    cd "${REPO_ROOT}"
    
    # Install dependencies if needed
    if [[ ! -d "node_modules" ]]; then
        print_substep "Installing dependencies..."
        if command -v yarn &> /dev/null; then
            yarn install
        else
            npm install
        fi
    else
        print_substep "Dependencies already installed"
    fi
    
    # Build the application
    print_substep "Running build..."
    if command -v yarn &> /dev/null; then
        yarn build
    else
        npm run build
    fi
    
    # Verify build output
    if [[ -d "${BUILD_DIR}" ]]; then
        local file_count=$(find "${BUILD_DIR}" -type f | wc -l | tr -d ' ')
        local dir_size=$(du -sh "${BUILD_DIR}" | cut -f1)
        print_success "Build completed successfully"
        print_substep "Build directory: ${BUILD_DIR}"
        print_substep "Files: ${file_count}"
        print_substep "Size: ${dir_size}"
    else
        print_error "Build failed - output directory not found"
        exit 1
    fi
    
    echo ""
}

################################################################################
# Install CDK Dependencies
################################################################################

install_cdk_dependencies() {
    print_step "Installing CDK dependencies..."
    
    cd "${INFRA_DIR}"
    
    if [[ ! -f "package.json" ]]; then
        print_error "package.json not found in ${INFRA_DIR}"
        exit 1
    fi
    
    print_substep "Running npm install..."
    npm install
    
    print_success "CDK dependencies installed"
    echo ""
}

################################################################################
# Check if CDK Bootstrap is Needed
################################################################################

check_bootstrap_needed() {
    if [[ "${SKIP_BOOTSTRAP_CHECK}" == true ]]; then
        print_info "Skipping bootstrap check"
        return 1  # Assume bootstrap is needed
    fi
    
    print_step "Checking if CDK bootstrap is needed..."
    
    local account_id=$(aws sts get-caller-identity --query Account --output text)
    local region=$(aws configure get region || echo "us-east-1")
    
    # Check if bootstrap stack exists
    if aws cloudformation describe-stacks --stack-name CDKToolkit --region "${region}" &> /dev/null; then
        print_success "CDK already bootstrapped in ${region}"
        print_substep "Account: ${account_id}"
        print_substep "Region: ${region}"
        echo ""
        return 0  # Bootstrap not needed
    else
        print_warning "CDK not bootstrapped in ${region}"
        echo ""
        return 1  # Bootstrap needed
    fi
}

################################################################################
# Bootstrap CDK
################################################################################

bootstrap_cdk() {
    if [[ "${FORCE_BOOTSTRAP}" == true ]]; then
        print_step "Bootstrapping CDK (forced)..."
    else
        if check_bootstrap_needed; then
            return  # Already bootstrapped
        fi
        print_step "Bootstrapping CDK..."
    fi
    
    cd "${INFRA_DIR}"
    
    print_substep "Running CDK bootstrap..."
    print_info "This may take a few minutes on first run..."
    
    if [[ "${VERBOSE}" == true ]]; then
        npx cdk bootstrap --verbose
    else
        npx cdk bootstrap
    fi
    
    print_success "CDK bootstrap completed"
    echo ""
}

################################################################################
# Synthesize CDK Stack
################################################################################

synthesize_stack() {
    print_step "Synthesizing CDK stack..."
    
    cd "${INFRA_DIR}"
    
    print_substep "Running CDK synth..."
    
    if [[ "${VERBOSE}" == true ]]; then
        npx cdk synth --verbose
    else
        npx cdk synth > /dev/null
    fi
    
    # Check if template was generated
    local template_file="${INFRA_DIR}/cdk.out/${STACK_NAME}.template.json"
    if [[ -f "${template_file}" ]]; then
        local template_size=$(du -h "${template_file}" | cut -f1)
        print_success "Stack synthesized successfully"
        print_substep "Template: ${template_file}"
        print_substep "Size: ${template_size}"
    else
        print_error "Stack synthesis failed - template not generated"
        exit 1
    fi
    
    echo ""
}

################################################################################
# Deploy CDK Stack
################################################################################

deploy_stack() {
    print_step "Deploying CDK stack..."
    
    cd "${INFRA_DIR}"
    
    print_info "Stack: ${STACK_NAME}"
    print_info "Deployment ID: ${DEPLOYMENT_ID}"
    
    if [[ "${NO_APPROVAL}" == true ]]; then
        print_substep "Deploying without approval..."
        if [[ "${VERBOSE}" == true ]]; then
            npx cdk deploy --require-approval never --verbose
        else
            npx cdk deploy --require-approval never
        fi
    else
        print_warning "Manual approval may be required for security changes"
        print_substep "Deploying..."
        if [[ "${VERBOSE}" == true ]]; then
            npx cdk deploy --verbose
        else
            npx cdk deploy
        fi
    fi
    
    print_success "Stack deployed successfully"
    echo ""
}

################################################################################
# Display Deployment Outputs
################################################################################

display_outputs() {
    print_step "Retrieving stack outputs..."
    
    local account_id=$(aws sts get-caller-identity --query Account --output text)
    local region=$(aws configure get region || echo "us-east-1")
    
    # Get stack outputs
    if aws cloudformation describe-stacks --stack-name "${STACK_NAME}" --region "${region}" &> /dev/null; then
        print_success "Stack deployed successfully!"
        echo ""
        
        print_header "DEPLOYMENT OUTPUTS"
        
        # Parse outputs
        local outputs=$(aws cloudformation describe-stacks \
            --stack-name "${STACK_NAME}" \
            --region "${region}" \
            --query 'Stacks[0].Outputs' \
            --output json)
        
        if [[ -n "${outputs}" ]] && [[ "${outputs}" != "null" ]]; then
            echo "${outputs}" | jq -r '.[] | "  \(.OutputKey): \(.OutputValue)"' || true
        fi
        
        echo ""
        print_header "ACCESS YOUR APPLICATION"
        
        # Get CloudFront URL
        local cf_url=$(echo "${outputs}" | jq -r '.[] | select(.OutputKey=="DistributionUrl") | .OutputValue' 2>/dev/null || true)
        if [[ -n "${cf_url}" ]] && [[ "${cf_url}" != "null" ]]; then
            echo -e "  ${BOLD}${GREEN}🌐 Application URL:${NC} ${CYAN}${cf_url}${NC}"
        fi
        
        echo ""
        print_info "Note: CloudFront distribution may take 5-10 minutes to fully deploy"
        print_info "DNS propagation may take additional time"
        
    else
        print_error "Could not retrieve stack outputs"
        print_info "Check AWS Console for deployment details"
    fi
    
    echo ""
}

################################################################################
# Deployment Summary
################################################################################

print_summary() {
    print_header "DEPLOYMENT SUMMARY"
    
    echo -e "  ${BOLD}Deployment ID:${NC} ${DEPLOYMENT_ID}"
    echo -e "  ${BOLD}Stack Name:${NC} ${STACK_NAME}"
    echo -e "  ${BOLD}Region:${NC} $(aws configure get region || echo 'us-east-1')"
    echo -e "  ${BOLD}Account:${NC} $(aws sts get-caller-identity --query Account --output text)"
    
    echo ""
    print_success "Deployment completed successfully! 🎉"
    echo ""
    
    print_info "Next steps:"
    echo "  1. Access your application using the CloudFront URL above"
    echo "  2. Test the application functionality"
    echo "  3. Configure custom domain (optional)"
    echo "  4. Set up monitoring and alerts (optional)"
    
    echo ""
}

################################################################################
# Error Handler
################################################################################

error_handler() {
    local line_no=$1
    echo ""
    print_error "Deployment failed at line ${line_no}"
    print_info "Check the error messages above for details"
    exit 1
}

trap 'error_handler ${LINENO}' ERR

################################################################################
# Main Execution
################################################################################

main() {
    # Parse command line arguments
    parse_args "$@"
    
    # Print banner
    print_header "AWS CDK DEPLOYMENT SCRIPT"
    echo -e "  ${BOLD}Project:${NC} React Landing Page Template"
    echo -e "  ${BOLD}Deployment ID:${NC} ${DEPLOYMENT_ID}"
    echo -e "  ${BOLD}Stack Name:${NC} ${STACK_NAME}"
    echo ""
    
    # Start deployment
    local start_time=$(date +%s)
    
    # Execute deployment steps
    check_prerequisites
    build_react_app
    install_cdk_dependencies
    bootstrap_cdk
    synthesize_stack
    deploy_stack
    display_outputs
    
    # Calculate duration
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    local minutes=$((duration / 60))
    local seconds=$((duration % 60))
    
    # Print summary
    print_summary
    
    echo -e "  ${BOLD}Deployment time:${NC} ${minutes}m ${seconds}s"
    echo ""
}

# Execute main function
main "$@"
