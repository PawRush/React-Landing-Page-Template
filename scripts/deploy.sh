#!/bin/bash

################################################################################
# Frontend Deployment Script
# 
# This script automates the deployment of the React Landing Page to AWS using
# AWS CDK with S3 and CloudFront.
#
# Usage:
#   ./scripts/deploy.sh [options]
#
# Options:
#   --skip-build       Skip the React application build step
#   --skip-bootstrap   Skip CDK bootstrap (if already bootstrapped)
#   --profile NAME     Use specific AWS CLI profile
#   --region REGION    Deploy to specific AWS region
#   --help             Show this help message
#
# Requirements:
#   - Node.js 18+ and npm/yarn
#   - AWS CLI configured with credentials
#   - AWS CDK CLI (will be installed if missing)
################################################################################

set -e  # Exit on error
set -u  # Exit on undefined variable

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color
BOLD='\033[1m'

# Deployment configuration
DEPLOYMENT_ID="React-Landing-Page-Template-1772444667"
STACK_NAME="${DEPLOYMENT_ID}-Stack"
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INFRA_DIR="${PROJECT_ROOT}/infra"
BUILD_DIR="${PROJECT_ROOT}/build"

# Default options
SKIP_BUILD=false
SKIP_BOOTSTRAP=false
AWS_PROFILE=""
AWS_REGION=""
VERBOSE=false

################################################################################
# Helper Functions
################################################################################

# Print colored message
print_message() {
    local color=$1
    shift
    echo -e "${color}${*}${NC}"
}

# Print section header
print_header() {
    echo ""
    echo -e "${BOLD}${CYAN}═══════════════════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}${CYAN}  $*${NC}"
    echo -e "${BOLD}${CYAN}═══════════════════════════════════════════════════════════════════${NC}"
    echo ""
}

# Print step
print_step() {
    echo -e "${BLUE}▶ ${BOLD}$*${NC}"
}

# Print success
print_success() {
    echo -e "${GREEN}✓ $*${NC}"
}

# Print warning
print_warning() {
    echo -e "${YELLOW}⚠ $*${NC}"
}

# Print error and exit
print_error() {
    echo -e "${RED}✗ ERROR: $*${NC}" >&2
    exit 1
}

# Print info
print_info() {
    echo -e "${CYAN}ℹ $*${NC}"
}

# Show spinner while running command
with_spinner() {
    local pid=$!
    local spin='-\|/'
    local i=0
    while kill -0 $pid 2>/dev/null; do
        i=$(( (i+1) %4 ))
        printf "\r${CYAN}${spin:$i:1}${NC} "
        sleep .1
    done
    printf "\r"
}

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

################################################################################
# Usage and Help
################################################################################

show_usage() {
    cat << EOF
${BOLD}Frontend Deployment Script${NC}

${BOLD}USAGE:${NC}
    ./scripts/deploy.sh [options]

${BOLD}OPTIONS:${NC}
    --skip-build         Skip the React application build step
    --skip-bootstrap     Skip CDK bootstrap (if already bootstrapped)
    --profile NAME       Use specific AWS CLI profile
    --region REGION      Deploy to specific AWS region
    --verbose            Show detailed output
    --help               Show this help message

${BOLD}EXAMPLES:${NC}
    # Full deployment (build + bootstrap + deploy)
    ./scripts/deploy.sh

    # Skip build if already built
    ./scripts/deploy.sh --skip-build

    # Deploy with specific AWS profile
    ./scripts/deploy.sh --profile production

    # Deploy to specific region
    ./scripts/deploy.sh --region us-west-2

    # Skip bootstrap if already done
    ./scripts/deploy.sh --skip-bootstrap

${BOLD}DEPLOYMENT INFO:${NC}
    Deployment ID:  ${DEPLOYMENT_ID}
    Stack Name:     ${STACK_NAME}
    Framework:      React (Create React App)
    Build Output:   ${BUILD_DIR}
    Infrastructure: ${INFRA_DIR}

${BOLD}REQUIREMENTS:${NC}
    ✓ Node.js 18+
    ✓ npm or yarn
    ✓ AWS CLI configured
    ✓ Valid AWS credentials

EOF
}

################################################################################
# Parse Command Line Arguments
################################################################################

parse_arguments() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            --skip-build)
                SKIP_BUILD=true
                shift
                ;;
            --skip-bootstrap)
                SKIP_BOOTSTRAP=true
                shift
                ;;
            --profile)
                AWS_PROFILE="$2"
                shift 2
                ;;
            --region)
                AWS_REGION="$2"
                shift 2
                ;;
            --verbose)
                VERBOSE=true
                shift
                ;;
            --help|-h)
                show_usage
                exit 0
                ;;
            *)
                print_error "Unknown option: $1\nUse --help for usage information"
                ;;
        esac
    done
}

################################################################################
# Validation Functions
################################################################################

check_prerequisites() {
    print_header "Checking Prerequisites"
    
    local all_good=true
    
    # Check Node.js
    print_step "Checking Node.js..."
    if command_exists node; then
        local node_version=$(node --version)
        print_success "Node.js found: ${node_version}"
    else
        print_error "Node.js is not installed. Please install Node.js 18 or higher."
        all_good=false
    fi
    
    # Check npm or yarn
    print_step "Checking package manager..."
    if command_exists yarn; then
        local yarn_version=$(yarn --version)
        print_success "Yarn found: ${yarn_version}"
        PACKAGE_MANAGER="yarn"
    elif command_exists npm; then
        local npm_version=$(npm --version)
        print_success "npm found: ${npm_version}"
        PACKAGE_MANAGER="npm"
    else
        print_error "Neither npm nor yarn is installed."
        all_good=false
    fi
    
    # Check AWS CLI
    print_step "Checking AWS CLI..."
    if command_exists aws; then
        local aws_version=$(aws --version 2>&1 | cut -d' ' -f1)
        print_success "AWS CLI found: ${aws_version}"
    else
        print_error "AWS CLI is not installed. Please install AWS CLI."
        all_good=false
    fi
    
    # Check AWS credentials
    print_step "Checking AWS credentials..."
    local aws_cmd="aws sts get-caller-identity"
    if [[ -n "$AWS_PROFILE" ]]; then
        aws_cmd="$aws_cmd --profile $AWS_PROFILE"
    fi
    if [[ -n "$AWS_REGION" ]]; then
        aws_cmd="$aws_cmd --region $AWS_REGION"
    fi
    
    if $aws_cmd >/dev/null 2>&1; then
        local account_id=$($aws_cmd --query Account --output text)
        local user_arn=$($aws_cmd --query Arn --output text)
        print_success "AWS credentials valid"
        print_info "  Account: ${account_id}"
        print_info "  Identity: ${user_arn}"
    else
        print_error "AWS credentials are not configured or invalid."
        print_info "Run: aws configure"
        all_good=false
    fi
    
    # Check project structure
    print_step "Checking project structure..."
    if [[ -d "$INFRA_DIR" ]]; then
        print_success "Infrastructure directory found"
    else
        print_error "Infrastructure directory not found: ${INFRA_DIR}"
        all_good=false
    fi
    
    if [[ -f "${PROJECT_ROOT}/package.json" ]]; then
        print_success "package.json found"
    else
        print_error "package.json not found in project root"
        all_good=false
    fi
    
    if [[ ! "$all_good" = true ]]; then
        print_error "Prerequisites check failed. Please fix the issues above."
    fi
    
    print_success "All prerequisites satisfied!"
}

check_infra_dependencies() {
    print_step "Checking infrastructure dependencies..."
    
    cd "$INFRA_DIR"
    
    if [[ ! -d "node_modules" ]]; then
        print_warning "Infrastructure dependencies not installed"
        print_step "Installing CDK dependencies..."
        npm install
        print_success "CDK dependencies installed"
    else
        print_success "Infrastructure dependencies already installed"
    fi
    
    cd "$PROJECT_ROOT"
}

################################################################################
# Build Functions
################################################################################

build_application() {
    if [[ "$SKIP_BUILD" = true ]]; then
        print_header "Skipping Application Build"
        print_warning "Build step skipped as requested"
        
        # Check if build directory exists
        if [[ ! -d "$BUILD_DIR" ]]; then
            print_error "Build directory not found: ${BUILD_DIR}\nCannot skip build when no build exists."
        fi
        
        print_info "Using existing build directory"
        return
    fi
    
    print_header "Building React Application"
    
    print_step "Cleaning previous build..."
    rm -rf "$BUILD_DIR"
    print_success "Previous build cleaned"
    
    print_step "Building application with ${PACKAGE_MANAGER}..."
    print_info "This may take 30-60 seconds..."
    
    cd "$PROJECT_ROOT"
    
    if [[ "$VERBOSE" = true ]]; then
        $PACKAGE_MANAGER run build
    else
        $PACKAGE_MANAGER run build > /dev/null 2>&1 &
        with_spinner
        wait $!
    fi
    
    if [[ -d "$BUILD_DIR" ]]; then
        local file_count=$(find "$BUILD_DIR" -type f | wc -l)
        local build_size=$(du -sh "$BUILD_DIR" | cut -f1)
        print_success "Application built successfully!"
        print_info "  Files: ${file_count}"
        print_info "  Size: ${build_size}"
    else
        print_error "Build failed - build directory not created"
    fi
}

################################################################################
# CDK Functions
################################################################################

bootstrap_cdk() {
    if [[ "$SKIP_BOOTSTRAP" = true ]]; then
        print_header "Skipping CDK Bootstrap"
        print_warning "Bootstrap step skipped as requested"
        print_info "Assuming CDK is already bootstrapped in this account/region"
        return
    fi
    
    print_header "Bootstrapping CDK"
    
    print_info "CDK Bootstrap creates necessary AWS resources for CDK deployments"
    print_info "This is only needed once per account/region combination"
    print_info "If already bootstrapped, this operation is idempotent (safe to re-run)"
    
    cd "$INFRA_DIR"
    
    local bootstrap_cmd="npx cdk bootstrap"
    if [[ -n "$AWS_PROFILE" ]]; then
        bootstrap_cmd="$bootstrap_cmd --profile $AWS_PROFILE"
    fi
    if [[ -n "$AWS_REGION" ]]; then
        bootstrap_cmd="$bootstrap_cmd --region $AWS_REGION"
    fi
    
    print_step "Running CDK bootstrap..."
    
    if [[ "$VERBOSE" = true ]]; then
        $bootstrap_cmd
    else
        $bootstrap_cmd > /tmp/cdk-bootstrap.log 2>&1
    fi
    
    if [[ $? -eq 0 ]]; then
        print_success "CDK bootstrapped successfully!"
    else
        print_error "CDK bootstrap failed. Check logs for details."
        if [[ "$VERBOSE" != true ]]; then
            cat /tmp/cdk-bootstrap.log
        fi
    fi
    
    cd "$PROJECT_ROOT"
}

compile_typescript() {
    print_header "Compiling CDK Infrastructure"
    
    cd "$INFRA_DIR"
    
    print_step "Compiling TypeScript to JavaScript..."
    
    if [[ "$VERBOSE" = true ]]; then
        npm run build
    else
        npm run build > /dev/null 2>&1
    fi
    
    if [[ $? -eq 0 ]]; then
        print_success "Infrastructure compiled successfully!"
    else
        print_error "TypeScript compilation failed"
    fi
    
    cd "$PROJECT_ROOT"
}

synthesize_stack() {
    print_header "Synthesizing CloudFormation Template"
    
    cd "$INFRA_DIR"
    
    print_step "Generating CloudFormation template..."
    print_info "This validates the CDK code and generates AWS CloudFormation"
    
    local synth_cmd="npx cdk synth"
    if [[ -n "$AWS_PROFILE" ]]; then
        synth_cmd="$synth_cmd --profile $AWS_PROFILE"
    fi
    if [[ -n "$AWS_REGION" ]]; then
        synth_cmd="$synth_cmd --region $AWS_REGION"
    fi
    
    if [[ "$VERBOSE" = true ]]; then
        $synth_cmd
    else
        $synth_cmd > /tmp/cdk-synth.log 2>&1
    fi
    
    if [[ $? -eq 0 ]]; then
        print_success "CloudFormation template synthesized!"
        
        if [[ -f "cdk.out/${STACK_NAME}.template.json" ]]; then
            local resource_count=$(jq '.Resources | length' "cdk.out/${STACK_NAME}.template.json")
            print_info "  Resources in stack: ${resource_count}"
        fi
    else
        print_error "CDK synthesis failed"
        if [[ "$VERBOSE" != true ]]; then
            cat /tmp/cdk-synth.log
        fi
    fi
    
    cd "$PROJECT_ROOT"
}

deploy_stack() {
    print_header "Deploying CDK Stack to AWS"
    
    cd "$INFRA_DIR"
    
    print_step "Deploying stack: ${STACK_NAME}"
    print_info "This will create/update:"
    print_info "  ✓ S3 bucket for static hosting"
    print_info "  ✓ CloudFront distribution (this can take 15-20 minutes)"
    print_info "  ✓ Origin Access Control (OAC)"
    print_info "  ✓ CloudFront Function for URL rewriting"
    print_info "  ✓ Security headers policy"
    print_info "  ✓ All necessary policies and permissions"
    echo ""
    
    local deploy_cmd="npx cdk deploy --require-approval never"
    if [[ -n "$AWS_PROFILE" ]]; then
        deploy_cmd="$deploy_cmd --profile $AWS_PROFILE"
    fi
    if [[ -n "$AWS_REGION" ]]; then
        deploy_cmd="$deploy_cmd --region $AWS_REGION"
    fi
    
    print_warning "CloudFront distribution creation is slow - please be patient!"
    echo ""
    
    # Always show deploy output
    $deploy_cmd
    
    if [[ $? -eq 0 ]]; then
        print_success "Stack deployed successfully!"
    else
        print_error "Stack deployment failed"
    fi
    
    cd "$PROJECT_ROOT"
}

get_stack_outputs() {
    print_header "Deployment Outputs"
    
    cd "$INFRA_DIR"
    
    local outputs_cmd="npx cdk deploy --outputs-file ../cdk-outputs.json"
    if [[ -n "$AWS_PROFILE" ]]; then
        outputs_cmd="aws cloudformation describe-stacks --stack-name $STACK_NAME --profile $AWS_PROFILE"
    else
        outputs_cmd="aws cloudformation describe-stacks --stack-name $STACK_NAME"
    fi
    if [[ -n "$AWS_REGION" ]]; then
        outputs_cmd="$outputs_cmd --region $AWS_REGION"
    fi
    
    print_step "Retrieving stack outputs..."
    
    local outputs=$($outputs_cmd --query 'Stacks[0].Outputs' 2>/dev/null)
    
    if [[ -n "$outputs" && "$outputs" != "null" ]]; then
        echo "$outputs" | jq -r '.[] | "  \(.OutputKey): \(.OutputValue)"' 2>/dev/null || echo "$outputs"
        
        # Extract and highlight the distribution URL
        local dist_url=$(echo "$outputs" | jq -r '.[] | select(.OutputKey=="DistributionUrl") | .OutputValue' 2>/dev/null)
        if [[ -n "$dist_url" && "$dist_url" != "null" ]]; then
            echo ""
            print_success "Your application is deployed!"
            echo ""
            print_message "$GREEN" "${BOLD}🌐 Access your application at:${NC}"
            print_message "$CYAN" "   ${BOLD}${dist_url}${NC}"
            echo ""
        fi
    else
        print_warning "Could not retrieve stack outputs"
        print_info "You can view outputs with: aws cloudformation describe-stacks --stack-name $STACK_NAME"
    fi
    
    cd "$PROJECT_ROOT"
}

################################################################################
# Main Deployment Flow
################################################################################

main() {
    # Parse command line arguments
    parse_arguments "$@"
    
    # Print deployment header
    clear
    echo ""
    print_message "$MAGENTA" "${BOLD}╔════════════════════════════════════════════════════════════════════╗${NC}"
    print_message "$MAGENTA" "${BOLD}║                                                                    ║${NC}"
    print_message "$MAGENTA" "${BOLD}║           AWS CDK Frontend Deployment Script                       ║${NC}"
    print_message "$MAGENTA" "${BOLD}║           React Landing Page Template                              ║${NC}"
    print_message "$MAGENTA" "${BOLD}║                                                                    ║${NC}"
    print_message "$MAGENTA" "${BOLD}╚════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    print_info "Deployment ID: ${BOLD}${DEPLOYMENT_ID}${NC}"
    print_info "Stack Name: ${BOLD}${STACK_NAME}${NC}"
    if [[ -n "$AWS_PROFILE" ]]; then
        print_info "AWS Profile: ${BOLD}${AWS_PROFILE}${NC}"
    fi
    if [[ -n "$AWS_REGION" ]]; then
        print_info "AWS Region: ${BOLD}${AWS_REGION}${NC}"
    fi
    echo ""
    
    # Deployment start time
    local start_time=$(date +%s)
    
    # Execute deployment steps
    check_prerequisites
    check_infra_dependencies
    build_application
    compile_typescript
    bootstrap_cdk
    synthesize_stack
    deploy_stack
    get_stack_outputs
    
    # Deployment end time
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    local minutes=$((duration / 60))
    local seconds=$((duration % 60))
    
    # Final summary
    print_header "Deployment Complete"
    print_success "All steps completed successfully!"
    print_info "Total deployment time: ${minutes}m ${seconds}s"
    echo ""
    print_message "$GREEN" "${BOLD}Next Steps:${NC}"
    print_message "$CYAN" "  1. Visit your application URL (shown above)"
    print_message "$CYAN" "  2. Test React Router navigation"
    print_message "$CYAN" "  3. Verify security headers"
    print_message "$CYAN" "  4. Check browser console for any errors"
    echo ""
    print_message "$YELLOW" "${BOLD}Useful Commands:${NC}"
    print_message "$CYAN" "  View stack in AWS Console:"
    print_message "$CYAN" "    aws cloudformation describe-stacks --stack-name $STACK_NAME"
    echo ""
    print_message "$CYAN" "  View CloudFront distribution:"
    print_message "$CYAN" "    aws cloudfront list-distributions --query \"DistributionList.Items[?Comment=='$DEPLOYMENT_ID']\""
    echo ""
    print_message "$CYAN" "  Destroy stack when done:"
    print_message "$CYAN" "    cd infra && npx cdk destroy"
    echo ""
    print_message "$GREEN" "${BOLD}✓ Deployment successful!${NC}"
    echo ""
}

################################################################################
# Script Entry Point
################################################################################

# Trap errors
trap 'print_error "Deployment failed at line $LINENO"' ERR

# Run main function
main "$@"
