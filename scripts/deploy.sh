#!/usr/bin/env bash
# =============================================================================
# deploy.sh — Full deployment script for React-Landing-Page-Template-1772802500
#
# Steps performed:
#   1. Validate environment (AWS credentials, required tools)
#   2. Install frontend dependencies
#   3. Build frontend application  (yarn build → build/)
#   4. Install CDK infrastructure dependencies
#   5. Bootstrap CDK environment   (cdk bootstrap)
#   6. Deploy CDK stack            (cdk deploy → S3 + CloudFront)
#   7. Sync build artifacts to S3  (aws s3 sync)
#   8. Invalidate CloudFront cache (aws cloudfront create-invalidation)
#   9. Print deployment URL
# =============================================================================

set -euo pipefail

# -----------------------------------------------------------------------------
# Configuration
# -----------------------------------------------------------------------------
DEPLOYMENT_ID="React-Landing-Page-Template-1772802500"
STACK_NAME="${DEPLOYMENT_ID}"
BUCKET_NAME="react-landing-page-template-1772802500"
AWS_REGION="${AWS_REGION:-us-east-1}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
INFRA_DIR="${REPO_ROOT}/infra"
BUILD_DIR="${REPO_ROOT}/build"

# Colours for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

log()     { echo -e "${CYAN}[deploy]${RESET} $*"; }
success() { echo -e "${GREEN}[✔]${RESET} $*"; }
warn()    { echo -e "${YELLOW}[warn]${RESET} $*"; }
error()   { echo -e "${RED}[✘] ERROR:${RESET} $*" >&2; exit 1; }
header()  { echo -e "\n${BOLD}${CYAN}==> $*${RESET}"; }

# -----------------------------------------------------------------------------
# Step 1 — Validate environment
# -----------------------------------------------------------------------------
header "Step 1: Validating environment"

command -v node  >/dev/null 2>&1 || error "node is not installed"
command -v npm   >/dev/null 2>&1 || error "npm is not installed"
command -v yarn  >/dev/null 2>&1 || { warn "yarn not found globally — will use 'npx yarn'"; YARN="npx yarn"; }
YARN="${YARN:-yarn}"
command -v aws   >/dev/null 2>&1 || error "AWS CLI is not installed"
command -v npx   >/dev/null 2>&1 || error "npx is not installed"

log "Node.js: $(node --version)"
log "npm:     $(npm --version)"
log "AWS CLI: $(aws --version 2>&1 | head -1)"

# Verify AWS credentials
AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text 2>/dev/null) \
  || error "AWS credentials not configured or invalid. Run 'aws configure' or set AWS_PROFILE."
AWS_IDENTITY=$(aws sts get-caller-identity --query Arn --output text)
log "AWS Account: ${AWS_ACCOUNT}"
log "AWS Identity: ${AWS_IDENTITY}"
log "AWS Region:  ${AWS_REGION}"
success "Environment validated"

# -----------------------------------------------------------------------------
# Step 2 — Install frontend dependencies
# -----------------------------------------------------------------------------
header "Step 2: Installing frontend dependencies"
cd "${REPO_ROOT}"
${YARN} install --frozen-lockfile
success "Frontend dependencies installed"

# -----------------------------------------------------------------------------
# Step 3 — Build frontend application
# -----------------------------------------------------------------------------
header "Step 3: Building frontend application"
cd "${REPO_ROOT}"
${YARN} build
[[ -d "${BUILD_DIR}" ]] || error "Build directory '${BUILD_DIR}' not found after build"
BUILD_FILES=$(find "${BUILD_DIR}" -type f | wc -l | tr -d ' ')
success "Frontend built — ${BUILD_FILES} files in build/"

# -----------------------------------------------------------------------------
# Step 4 — Install CDK infrastructure dependencies
# -----------------------------------------------------------------------------
header "Step 4: Installing CDK infrastructure dependencies"
cd "${INFRA_DIR}"
npm ci
success "CDK dependencies installed"

# -----------------------------------------------------------------------------
# Step 5 — Bootstrap CDK environment
# -----------------------------------------------------------------------------
header "Step 5: Bootstrapping CDK environment (aws://${AWS_ACCOUNT}/${AWS_REGION})"
cd "${INFRA_DIR}"
npx cdk bootstrap "aws://${AWS_ACCOUNT}/${AWS_REGION}" \
  --cloudformation-execution-policies arn:aws:iam::aws:policy/AdministratorAccess
success "CDK environment bootstrapped"

# -----------------------------------------------------------------------------
# Step 6 — Deploy CDK stack (provisions S3 + CloudFront)
# -----------------------------------------------------------------------------
header "Step 6: Deploying CDK stack '${STACK_NAME}'"
cd "${INFRA_DIR}"
npx cdk deploy "${STACK_NAME}" \
  --require-approval never \
  --outputs-file /tmp/cdk-outputs-${DEPLOYMENT_ID}.json \
  --progress events

[[ -f /tmp/cdk-outputs-${DEPLOYMENT_ID}.json ]] \
  || error "CDK outputs file not found — stack may have failed to deploy"

success "CDK stack deployed"

# -----------------------------------------------------------------------------
# Parse CDK outputs
# -----------------------------------------------------------------------------
DISTRIBUTION_ID=$(jq -r ".\"${STACK_NAME}\".DistributionId // empty" /tmp/cdk-outputs-${DEPLOYMENT_ID}.json)
DISTRIBUTION_URL=$(jq -r ".\"${STACK_NAME}\".DistributionUrl // empty" /tmp/cdk-outputs-${DEPLOYMENT_ID}.json)

[[ -n "${DISTRIBUTION_ID}" ]]  || error "Could not parse DistributionId from CDK outputs"
[[ -n "${DISTRIBUTION_URL}" ]] || error "Could not parse DistributionUrl from CDK outputs"

log "S3 Bucket:        ${BUCKET_NAME}"
log "Distribution ID:  ${DISTRIBUTION_ID}"
log "Distribution URL: ${DISTRIBUTION_URL}"

# -----------------------------------------------------------------------------
# Step 7 — Sync build artifacts to S3
# -----------------------------------------------------------------------------
header "Step 7: Syncing build artifacts to s3://${BUCKET_NAME}"
cd "${REPO_ROOT}"

# Sync immutable hashed assets (JS/CSS chunks) with long cache TTL
aws s3 sync build/ "s3://${BUCKET_NAME}" \
  --region "${AWS_REGION}" \
  --delete \
  --cache-control "public, max-age=31536000, immutable" \
  --exclude "index.html" \
  --exclude "*.map" \
  --exclude "asset-manifest.json" \
  --exclude "robots.txt" \
  --exclude "manifest.json"

# Sync root/non-hashed files with no-cache so browsers always revalidate
aws s3 sync build/ "s3://${BUCKET_NAME}" \
  --region "${AWS_REGION}" \
  --cache-control "public, no-cache, must-revalidate" \
  --include "index.html" \
  --include "asset-manifest.json" \
  --include "robots.txt" \
  --include "manifest.json"

SYNCED_FILES=$(aws s3 ls "s3://${BUCKET_NAME}" --recursive | wc -l | tr -d ' ')
success "Synced ${SYNCED_FILES} files to S3"

# -----------------------------------------------------------------------------
# Step 8 — Invalidate CloudFront cache
# -----------------------------------------------------------------------------
header "Step 8: Invalidating CloudFront cache (distribution: ${DISTRIBUTION_ID})"
INVALIDATION_ID=$(aws cloudfront create-invalidation \
  --distribution-id "${DISTRIBUTION_ID}" \
  --paths "/*" \
  --query 'Invalidation.Id' \
  --output text)

success "Cache invalidation created: ${INVALIDATION_ID}"
log "Waiting for invalidation to complete..."
aws cloudfront wait invalidation-completed \
  --distribution-id "${DISTRIBUTION_ID}" \
  --id "${INVALIDATION_ID}"
success "Cache invalidation completed"

# -----------------------------------------------------------------------------
# Step 9 — Done
# -----------------------------------------------------------------------------
header "Deployment complete!"
echo -e ""
echo -e "  ${BOLD}Deployment ID:${RESET}  ${DEPLOYMENT_ID}"
echo -e "  ${BOLD}S3 Bucket:${RESET}      ${BUCKET_NAME}"
echo -e "  ${BOLD}Distribution ID:${RESET} ${DISTRIBUTION_ID}"
echo -e "  ${BOLD}URL:${RESET}            ${GREEN}${DISTRIBUTION_URL}${RESET}"
echo -e ""
