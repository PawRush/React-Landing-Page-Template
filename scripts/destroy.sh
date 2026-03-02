#!/bin/bash

################################################################################
# Frontend Stack Destruction Script
#
# This script safely destroys the CDK stack and cleans up all AWS resources.
#
# Usage:
#   ./scripts/destroy.sh [options]
#
# Options:
#   --profile NAME     Use specific AWS CLI profile
#   --region REGION    Target specific AWS region
#   --force            Skip confirmation prompt
#   --help             Show this help message
################################################################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'
BOLD='\033[1m'

# Configuration
DEPLOYMENT_ID="React-Landing-Page-Template-1772444667"
STACK_NAME="${DEPLOYMENT_ID}-Stack"
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INFRA_DIR="${PROJECT_ROOT}/infra"

# Options
AWS_PROFILE=""
AWS_REGION=""
FORCE=false

print_error() {
    echo -e "${RED}✗ ERROR: $*${NC}" >&2
    exit 1
}

print_warning() {
    echo -e "${YELLOW}⚠ $*${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $*${NC}"
}

print_info() {
    echo -e "${CYAN}ℹ $*${NC}"
}

show_usage() {
    cat << EOF
${BOLD}Frontend Stack Destruction Script${NC}

${BOLD}USAGE:${NC}
    ./scripts/destroy.sh [options]

${BOLD}OPTIONS:${NC}
    --profile NAME     Use specific AWS CLI profile
    --region REGION    Target specific AWS region
    --force            Skip confirmation prompt
    --help             Show this help message

${BOLD}EXAMPLE:${NC}
    ./scripts/destroy.sh
    ./scripts/destroy.sh --force
    ./scripts/destroy.sh --profile production --region us-west-2

${BOLD}WHAT WILL BE DELETED:${NC}
    ✗ CloudFormation Stack: ${STACK_NAME}
    ✗ S3 Bucket (all contents will be deleted)
    ✗ CloudFront Distribution
    ✗ Origin Access Control
    ✗ CloudFront Function
    ✗ Security Headers Policy
    ✗ All associated resources

${BOLD}WARNING:${NC}
    This action is irreversible. All data will be permanently deleted.

EOF
}

parse_arguments() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            --profile)
                AWS_PROFILE="$2"
                shift 2
                ;;
            --region)
                AWS_REGION="$2"
                shift 2
                ;;
            --force)
                FORCE=true
                shift
                ;;
            --help|-h)
                show_usage
                exit 0
                ;;
            *)
                print_error "Unknown option: $1"
                ;;
        esac
    done
}

confirm_destroy() {
    if [[ "$FORCE" = true ]]; then
        return 0
    fi
    
    echo ""
    print_warning "═══════════════════════════════════════════════════════════════"
    print_warning "                    ⚠️  DESTRUCTIVE OPERATION  ⚠️"
    print_warning "═══════════════════════════════════════════════════════════════"
    echo ""
    print_warning "This will permanently delete:"
    echo "  • Stack: ${STACK_NAME}"
    echo "  • S3 Bucket and all files"
    echo "  • CloudFront Distribution"
    echo "  • All associated AWS resources"
    echo ""
    print_warning "This action CANNOT be undone!"
    echo ""
    
    read -p "Are you sure you want to destroy the stack? (type 'yes' to confirm): " confirmation
    
    if [[ "$confirmation" != "yes" ]]; then
        print_info "Destruction cancelled."
        exit 0
    fi
}

destroy_stack() {
    cd "$INFRA_DIR"
    
    echo ""
    print_info "Starting stack destruction..."
    echo ""
    
    local destroy_cmd="npx cdk destroy --force"
    if [[ -n "$AWS_PROFILE" ]]; then
        destroy_cmd="$destroy_cmd --profile $AWS_PROFILE"
    fi
    if [[ -n "$AWS_REGION" ]]; then
        destroy_cmd="$destroy_cmd --region $AWS_REGION"
    fi
    
    $destroy_cmd
    
    if [[ $? -eq 0 ]]; then
        echo ""
        print_success "Stack destroyed successfully!"
        print_info "All AWS resources have been cleaned up."
    else
        print_error "Stack destruction failed"
    fi
    
    cd "$PROJECT_ROOT"
}

main() {
    parse_arguments "$@"
    
    echo ""
    echo -e "${RED}${BOLD}Stack Destruction Script${NC}"
    echo -e "${RED}Deployment ID: ${DEPLOYMENT_ID}${NC}"
    echo -e "${RED}Stack Name: ${STACK_NAME}${NC}"
    echo ""
    
    confirm_destroy
    destroy_stack
    
    echo ""
    print_success "Cleanup complete!"
    echo ""
}

main "$@"
