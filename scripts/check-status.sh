#!/bin/bash

################################################################################
# Deployment Status Check Script
#
# This script checks the status of the deployed stack and resources.
#
# Usage:
#   ./scripts/check-status.sh [options]
################################################################################

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'
BOLD='\033[1m'

# Configuration
DEPLOYMENT_ID="React-Landing-Page-Template-1772444667"
STACK_NAME="${DEPLOYMENT_ID}-Stack"

# Options
AWS_PROFILE=""
AWS_REGION=""

print_info() {
    echo -e "${CYAN}$*${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $*${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $*${NC}"
}

print_error() {
    echo -e "${RED}✗ $*${NC}"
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
            *)
                shift
                ;;
        esac
    done
}

check_stack() {
    local aws_cmd="aws cloudformation describe-stacks --stack-name $STACK_NAME"
    if [[ -n "$AWS_PROFILE" ]]; then
        aws_cmd="$aws_cmd --profile $AWS_PROFILE"
    fi
    if [[ -n "$AWS_REGION" ]]; then
        aws_cmd="$aws_cmd --region $AWS_REGION"
    fi
    
    echo ""
    print_info "═══════════════════════════════════════════════════════════════"
    print_info "  CloudFormation Stack Status"
    print_info "═══════════════════════════════════════════════════════════════"
    echo ""
    
    if stack_info=$($aws_cmd 2>/dev/null); then
        local status=$(echo "$stack_info" | jq -r '.Stacks[0].StackStatus')
        local creation=$(echo "$stack_info" | jq -r '.Stacks[0].CreationTime')
        
        echo "  Stack Name: ${BOLD}${STACK_NAME}${NC}"
        
        case "$status" in
            *COMPLETE)
                print_success "  Status: $status"
                ;;
            *PROGRESS)
                print_warning "  Status: $status"
                ;;
            *FAILED|*ROLLBACK*)
                print_error "  Status: $status"
                ;;
        esac
        
        echo "  Created: $creation"
        echo ""
        
        # Show outputs
        print_info "Stack Outputs:"
        echo "$stack_info" | jq -r '.Stacks[0].Outputs[] | "  \(.OutputKey): \(.OutputValue)"' 2>/dev/null || echo "  No outputs"
        
    else
        print_error "Stack not found: $STACK_NAME"
        echo "  The stack may not be deployed yet."
    fi
}

check_distribution() {
    local aws_cmd="aws cloudfront list-distributions"
    if [[ -n "$AWS_PROFILE" ]]; then
        aws_cmd="$aws_cmd --profile $AWS_PROFILE"
    fi
    
    echo ""
    print_info "═══════════════════════════════════════════════════════════════"
    print_info "  CloudFront Distribution Status"
    print_info "═══════════════════════════════════════════════════════════════"
    echo ""
    
    if dist_info=$($aws_cmd --query "DistributionList.Items[?Comment=='$DEPLOYMENT_ID']" 2>/dev/null); then
        if [[ "$dist_info" != "[]" && "$dist_info" != "null" ]]; then
            local dist_id=$(echo "$dist_info" | jq -r '.[0].Id')
            local status=$(echo "$dist_info" | jq -r '.[0].Status')
            local domain=$(echo "$dist_info" | jq -r '.[0].DomainName')
            local enabled=$(echo "$dist_info" | jq -r '.[0].Enabled')
            
            echo "  Distribution ID: ${BOLD}${dist_id}${NC}"
            echo "  Status: $status"
            echo "  Domain: https://${domain}"
            echo "  Enabled: $enabled"
        else
            print_warning "No CloudFront distribution found for this deployment"
        fi
    else
        print_warning "Could not check CloudFront distributions"
    fi
}

check_bucket() {
    local bucket_name=$(echo "$DEPLOYMENT_ID" | tr '[:upper:]' '[:lower:]')-website
    local aws_cmd="aws s3 ls s3://${bucket_name}"
    if [[ -n "$AWS_PROFILE" ]]; then
        aws_cmd="$aws_cmd --profile $AWS_PROFILE"
    fi
    if [[ -n "$AWS_REGION" ]]; then
        aws_cmd="$aws_cmd --region $AWS_REGION"
    fi
    
    echo ""
    print_info "═══════════════════════════════════════════════════════════════"
    print_info "  S3 Bucket Status"
    print_info "═══════════════════════════════════════════════════════════════"
    echo ""
    
    if $aws_cmd >/dev/null 2>&1; then
        print_success "Bucket exists: ${bucket_name}"
        
        local file_count=$($aws_cmd --recursive | wc -l)
        echo "  Files: $file_count"
        
        local size_cmd="aws s3 ls s3://${bucket_name} --recursive --human-readable --summarize"
        if [[ -n "$AWS_PROFILE" ]]; then
            size_cmd="$size_cmd --profile $AWS_PROFILE"
        fi
        $size_cmd 2>/dev/null | grep "Total Size" || true
    else
        print_warning "Bucket not found: ${bucket_name}"
    fi
}

main() {
    parse_arguments "$@"
    
    echo ""
    echo -e "${BOLD}${CYAN}Deployment Status Check${NC}"
    echo -e "${CYAN}Deployment ID: ${DEPLOYMENT_ID}${NC}"
    echo ""
    
    check_stack
    check_distribution
    check_bucket
    
    echo ""
    print_success "Status check complete!"
    echo ""
}

main "$@"
