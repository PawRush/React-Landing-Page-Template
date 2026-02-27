#!/bin/bash

################################################################################
# Status Script for React Landing Page Template
# 
# Check the current deployment status and retrieve outputs
#
# Deployment ID: React-Landing-Page-Template-1772211286
################################################################################

set -e

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'
BOLD='\033[1m'

DEPLOYMENT_ID="React-Landing-Page-Template-1772211286"
STACK_NAME="${DEPLOYMENT_ID}-Stack"

print_header() {
    echo -e "\n${BOLD}${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BOLD}${CYAN}$1${NC}"
    echo -e "${BOLD}${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

print_header "📊 DEPLOYMENT STATUS"

# Check AWS credentials
if ! aws sts get-caller-identity &> /dev/null; then
    print_error "AWS credentials not configured"
    exit 1
fi

ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REGION=$(aws configure get region || echo "us-east-1")

echo -e "${BOLD}Account:${NC} ${ACCOUNT_ID}"
echo -e "${BOLD}Region:${NC} ${REGION}"
echo -e "${BOLD}Stack:${NC} ${STACK_NAME}"
echo ""

# Check stack status
if aws cloudformation describe-stacks --stack-name "${STACK_NAME}" --region "${REGION}" &> /dev/null; then
    
    STACK_STATUS=$(aws cloudformation describe-stacks \
        --stack-name "${STACK_NAME}" \
        --region "${REGION}" \
        --query 'Stacks[0].StackStatus' \
        --output text)
    
    case "${STACK_STATUS}" in
        *COMPLETE)
            print_success "Stack Status: ${STACK_STATUS}"
            ;;
        *IN_PROGRESS)
            echo -e "${YELLOW}⏳${NC} Stack Status: ${STACK_STATUS}"
            ;;
        *FAILED|*ROLLBACK*)
            print_error "Stack Status: ${STACK_STATUS}"
            ;;
        *)
            print_info "Stack Status: ${STACK_STATUS}"
            ;;
    esac
    
    echo ""
    print_header "📤 STACK OUTPUTS"
    
    OUTPUTS=$(aws cloudformation describe-stacks \
        --stack-name "${STACK_NAME}" \
        --region "${REGION}" \
        --query 'Stacks[0].Outputs' \
        --output json)
    
    if [[ -n "${OUTPUTS}" ]] && [[ "${OUTPUTS}" != "null" ]]; then
        echo "${OUTPUTS}" | jq -r '.[] | "\(.OutputKey):\n  \(.OutputValue)\n"' 2>/dev/null || \
        echo "${OUTPUTS}" | python3 -m json.tool
    else
        print_info "No outputs available"
    fi
    
    echo ""
    print_header "🌐 APPLICATION URL"
    
    CF_URL=$(echo "${OUTPUTS}" | jq -r '.[] | select(.OutputKey=="DistributionUrl") | .OutputValue' 2>/dev/null || echo "")
    
    if [[ -n "${CF_URL}" ]] && [[ "${CF_URL}" != "null" ]]; then
        echo -e "  ${BOLD}${GREEN}Application URL:${NC} ${CYAN}${CF_URL}${NC}"
        echo ""
        
        # Test if URL is accessible
        print_info "Testing URL accessibility..."
        if curl -s -o /dev/null -w "%{http_code}" "${CF_URL}" | grep -q "200"; then
            print_success "Application is accessible"
        else
            echo -e "${YELLOW}⏳${NC} Application may still be deploying or URL not yet propagated"
        fi
    else
        print_info "Application URL not found in outputs"
    fi
    
    echo ""
    print_header "📦 STACK RESOURCES"
    
    RESOURCE_COUNT=$(aws cloudformation describe-stack-resources \
        --stack-name "${STACK_NAME}" \
        --region "${REGION}" \
        --query 'StackResources' \
        --output json | jq '. | length')
    
    echo -e "${BOLD}Total Resources:${NC} ${RESOURCE_COUNT}"
    echo ""
    
    aws cloudformation describe-stack-resources \
        --stack-name "${STACK_NAME}" \
        --region "${REGION}" \
        --query 'StackResources[*].[ResourceType,LogicalResourceId,ResourceStatus]' \
        --output table
    
else
    print_error "Stack not found: ${STACK_NAME}"
    print_info "The stack may not be deployed yet"
    echo ""
    print_info "Deploy the stack with: ./scripts/deploy.sh"
fi

echo ""

