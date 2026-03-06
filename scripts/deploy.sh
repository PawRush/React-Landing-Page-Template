#!/usr/bin/env bash
# =============================================================================
# deploy.sh — Full deployment script for React Landing Page Template
# Deployment ID: React-Landing-Page-Template-1772798486
# =============================================================================
set -euo pipefail

# ── Configuration ─────────────────────────────────────────────────────────────
DEPLOYMENT_ID="React-Landing-Page-Template-1772798486"
STACK_NAME="${DEPLOYMENT_ID}"
S3_BUCKET="react-landing-page-template-1772798486"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
BUILD_DIR="${REPO_ROOT}/build"
INFRA_DIR="${REPO_ROOT}/infra"

# ── Colours ───────────────────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'
log_info()    { echo -e "${CYAN}[INFO]${NC}  $*"; }
log_success() { echo -e "${GREEN}[OK]${NC}    $*"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
log_error()   { echo -e "${RED}[ERROR]${NC} $*" >&2; }

# ── Helper: require a command ──────────────────────────────────────────────────
require() {
  if ! command -v "$1" &>/dev/null; then
    log_error "Required tool not found: $1"
    exit 1
  fi
}

# =============================================================================
# STEP 1 — Pre-flight checks
# =============================================================================
step_preflight() {
  log_info "Step 1/5 — Pre-flight checks"
  require node
  require npm
  require aws
  require npx

  NODE_VER=$(node --version)
  AWS_VER=$(aws --version 2>&1 | head -1)
  log_success "Node.js: ${NODE_VER}"
  log_success "AWS CLI: ${AWS_VER}"

  # Verify AWS credentials are configured
  if ! aws sts get-caller-identity &>/dev/null; then
    log_error "AWS credentials not configured or invalid. Run 'aws configure' first."
    exit 1
  fi
  ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
  REGION=$(aws configure get region || echo "${AWS_DEFAULT_REGION:-us-east-1}")
  log_success "AWS Account: ${ACCOUNT_ID} | Region: ${REGION}"
}

# =============================================================================
# STEP 2 — Install dependencies & build the React app
# =============================================================================
step_build() {
  log_info "Step 2/5 — Installing dependencies and building React app"
  cd "${REPO_ROOT}"

  if [ -f "yarn.lock" ]; then
    log_info "Detected yarn.lock — using yarn"
    require yarn
    yarn install --frozen-lockfile
    yarn build
  else
    log_info "Using npm"
    npm ci
    npm run build
  fi

  if [ ! -d "${BUILD_DIR}" ]; then
    log_error "Build output directory '${BUILD_DIR}' not found after build step."
    exit 1
  fi
  log_success "React build complete → ${BUILD_DIR}"
}

# =============================================================================
# STEP 3 — CDK bootstrap
# =============================================================================
step_bootstrap() {
  log_info "Step 3/5 — CDK bootstrap (idempotent)"
  cd "${INFRA_DIR}"

  ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
  REGION=$(aws configure get region 2>/dev/null || echo "${AWS_DEFAULT_REGION:-us-east-1}")

  npx cdk bootstrap "aws://${ACCOUNT_ID}/${REGION}" \
    --toolkit-stack-name CDKToolkit \
    --cloudformation-execution-policies "arn:aws:iam::aws:policy/AdministratorAccess"

  log_success "CDK bootstrap complete for aws://${ACCOUNT_ID}/${REGION}"
}

# =============================================================================
# STEP 4 — CDK deploy (S3 bucket + CloudFront distribution)
# =============================================================================
step_cdk_deploy() {
  log_info "Step 4/5 — CDK deploy stack: ${STACK_NAME}"
  cd "${INFRA_DIR}"

  npx cdk deploy "${STACK_NAME}" \
    --require-approval never \
    --outputs-file "${INFRA_DIR}/cdk-outputs.json" \
    --verbose

  log_success "CDK deploy complete"

  # Parse and display outputs
  if [ -f "${INFRA_DIR}/cdk-outputs.json" ]; then
    log_info "Stack outputs:"
    cat "${INFRA_DIR}/cdk-outputs.json"
  fi
}

# =============================================================================
# STEP 5 — Sync build assets to S3 and invalidate CloudFront cache
# =============================================================================
step_sync_and_invalidate() {
  log_info "Step 5/5 — Syncing build assets to S3 and invalidating CloudFront cache"

  # Resolve bucket name and distribution ID from CDK outputs (fallback to defaults)
  if [ -f "${INFRA_DIR}/cdk-outputs.json" ]; then
    RESOLVED_BUCKET=$(python3 -c "
import json, sys
data = json.load(open('${INFRA_DIR}/cdk-outputs.json'))
stack = data.get('${STACK_NAME}', {})
print(stack.get('BucketName', '${S3_BUCKET}'))
" 2>/dev/null || echo "${S3_BUCKET}")

    DISTRIBUTION_ID=$(python3 -c "
import json, sys
data = json.load(open('${INFRA_DIR}/cdk-outputs.json'))
stack = data.get('${STACK_NAME}', {})
print(stack.get('DistributionId', ''))
" 2>/dev/null || echo "")
  else
    RESOLVED_BUCKET="${S3_BUCKET}"
    DISTRIBUTION_ID=""
  fi

  log_info "Target S3 bucket: s3://${RESOLVED_BUCKET}"

  # Sync with cache-control headers:
  # - HTML files: no-cache (always revalidate)
  # - Static assets (JS/CSS/media): immutable 1-year cache (hashed filenames)

  log_info "Uploading HTML files (no-cache)..."
  aws s3 sync "${BUILD_DIR}" "s3://${RESOLVED_BUCKET}" \
    --exclude "*" \
    --include "*.html" \
    --cache-control "no-cache, no-store, must-revalidate" \
    --delete

  log_info "Uploading static assets (1-year immutable cache)..."
  aws s3 sync "${BUILD_DIR}" "s3://${RESOLVED_BUCKET}" \
    --exclude "*.html" \
    --cache-control "public, max-age=31536000, immutable" \
    --delete

  log_success "S3 sync complete → s3://${RESOLVED_BUCKET}"

  # Invalidate CloudFront cache if distribution ID is available
  if [ -n "${DISTRIBUTION_ID}" ]; then
    log_info "Invalidating CloudFront distribution: ${DISTRIBUTION_ID}"
    INVALIDATION_ID=$(aws cloudfront create-invalidation \
      --distribution-id "${DISTRIBUTION_ID}" \
      --paths "/*" \
      --query 'Invalidation.Id' \
      --output text)
    log_success "CloudFront invalidation created: ${INVALIDATION_ID}"
  else
    log_warn "Distribution ID not found — skipping CloudFront invalidation"
  fi

  # Print the site URL
  if [ -f "${INFRA_DIR}/cdk-outputs.json" ]; then
    SITE_URL=$(python3 -c "
import json
data = json.load(open('${INFRA_DIR}/cdk-outputs.json'))
stack = data.get('${STACK_NAME}', {})
print(stack.get('DistributionDomainName', ''))
" 2>/dev/null || echo "")
    if [ -n "${SITE_URL}" ]; then
      log_success "🚀 Site is live at: ${SITE_URL}"
    fi
  fi
}

# =============================================================================
# MAIN
# =============================================================================
main() {
  echo ""
  echo -e "${CYAN}============================================================${NC}"
  echo -e "${CYAN}  Deploying: React Landing Page Template${NC}"
  echo -e "${CYAN}  Deployment ID: ${DEPLOYMENT_ID}${NC}"
  echo -e "${CYAN}============================================================${NC}"
  echo ""

  step_preflight
  step_build
  step_bootstrap
  step_cdk_deploy
  step_sync_and_invalidate

  echo ""
  echo -e "${GREEN}============================================================${NC}"
  echo -e "${GREEN}  Deployment complete!${NC}"
  echo -e "${GREEN}============================================================${NC}"
  echo ""
}

main "$@"
