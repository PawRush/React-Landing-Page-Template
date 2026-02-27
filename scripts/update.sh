#!/bin/bash

################################################################################
# Update Script for React Landing Page Template
# 
# Quick update script for redeploying after code changes
# Skips bootstrap check and rebuilds the application
#
# Deployment ID: React-Landing-Page-Template-1772211286
################################################################################

set -e

# Color codes
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'
BOLD='\033[1m'

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

print_header() {
    echo -e "\n${BOLD}${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BOLD}${CYAN}$1${NC}"
    echo -e "${BOLD}${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

print_header "🔄 QUICK UPDATE DEPLOYMENT"

print_info "Rebuilding and redeploying application..."
print_info "This skips bootstrap check for faster updates"

echo ""

# Call the main deploy script with optimized flags
exec "${REPO_ROOT}/scripts/deploy.sh" --skip-bootstrap-check --no-approval "$@"

