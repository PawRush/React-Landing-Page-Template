#!/usr/bin/env bash
set -euo pipefail

# =============================================================================
# deploy.sh — Build, bootstrap, and deploy React Landing Page Template to AWS
# Deployment ID: React-Landing-Page-Template-1772787880
# =============================================================================

DEPLOYMENT_ID="React-Landing-Page-Template-1772787880"
STACK_NAME="${DEPLOYMENT_ID}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INFRA_DIR="${REPO_ROOT}/infra"
BUILD_DIR="${REPO_ROOT}/build"

echo "======================================================"
echo " Deploying: ${DEPLOYMENT_ID}"
echo " Repo root: ${REPO_ROOT}"
echo "======================================================"

# ------------------------------------------------------------------------------
# 1. Verify AWS credentials
# ------------------------------------------------------------------------------
echo ""
echo "[1/5] Verifying AWS credentials..."
aws sts get-caller-identity
echo "✅ AWS credentials OK"

# ------------------------------------------------------------------------------
# 2. Install frontend dependencies & build
# ------------------------------------------------------------------------------
echo ""
echo "[2/5] Installing frontend dependencies..."
cd "${REPO_ROOT}"
yarn install --frozen-lockfile

echo ""
echo "[2/5] Building frontend (yarn build)..."
yarn build

if [ ! -d "${BUILD_DIR}" ]; then
  echo "❌ Build output directory '${BUILD_DIR}' not found. Build may have failed."
  exit 1
fi
echo "✅ Frontend build complete → ${BUILD_DIR}"

# ------------------------------------------------------------------------------
# 3. Install CDK infra dependencies
# ------------------------------------------------------------------------------
echo ""
echo "[3/5] Installing CDK infra dependencies..."
cd "${INFRA_DIR}"
npm ci

# ------------------------------------------------------------------------------
# 4. CDK Bootstrap (idempotent — safe to run every time)
# ------------------------------------------------------------------------------
echo ""
echo "[4/5] Bootstrapping CDK environment..."
npx cdk bootstrap
echo "✅ CDK bootstrap complete"

# ------------------------------------------------------------------------------
# 5. CDK Deploy
# ------------------------------------------------------------------------------
echo ""
echo "[5/5] Deploying CDK stack: ${STACK_NAME}..."
npx cdk deploy "${STACK_NAME}" \
  --require-approval never \
  --outputs-file "${REPO_ROOT}/cdk-outputs.json"

echo ""
echo "✅ CDK deployment complete"

# ------------------------------------------------------------------------------
# 6. Upload build assets to S3
# ------------------------------------------------------------------------------
echo ""
echo "[6/6] Uploading build assets to S3..."

if [ ! -f "${REPO_ROOT}/cdk-outputs.json" ]; then
  echo "❌ cdk-outputs.json not found. Cannot determine S3 bucket name."
  exit 1
fi

BUCKET_NAME=$(node -e "
  const o = require('${REPO_ROOT}/cdk-outputs.json');
  const stack = o['${STACK_NAME}'];
  const key = Object.keys(stack).find(k => k.includes('BucketName'));
  console.log(stack[key]);
")

DISTRIBUTION_URL=$(node -e "
  const o = require('${REPO_ROOT}/cdk-outputs.json');
  const stack = o['${STACK_NAME}'];
  const key = Object.keys(stack).find(k => k.includes('DistributionUrl'));
  console.log(stack[key]);
")

DISTRIBUTION_ID=$(node -e "
  const o = require('${REPO_ROOT}/cdk-outputs.json');
  const stack = o['${STACK_NAME}'];
  const key = Object.keys(stack).find(k => k.includes('DistributionId'));
  console.log(stack[key]);
")

echo "  S3 Bucket:          ${BUCKET_NAME}"
echo "  CloudFront URL:     ${DISTRIBUTION_URL}"
echo "  Distribution ID:    ${DISTRIBUTION_ID}"

aws s3 sync "${BUILD_DIR}/" "s3://${BUCKET_NAME}/" \
  --delete \
  --cache-control "public, max-age=31536000, immutable" \
  --exclude "index.html" \
  --exclude "*.json"

# index.html and JSON manifests must not be cached aggressively
aws s3 sync "${BUILD_DIR}/" "s3://${BUCKET_NAME}/" \
  --delete \
  --cache-control "no-cache, no-store, must-revalidate" \
  --include "index.html" \
  --include "*.json" \
  --exclude "*"

echo "✅ Assets uploaded to s3://${BUCKET_NAME}/"

# ------------------------------------------------------------------------------
# 7. Invalidate CloudFront cache
# ------------------------------------------------------------------------------
echo ""
echo "Invalidating CloudFront cache for distribution: ${DISTRIBUTION_ID}..."
aws cloudfront create-invalidation \
  --distribution-id "${DISTRIBUTION_ID}" \
  --paths "/*"
echo "✅ CloudFront cache invalidation triggered"

# ------------------------------------------------------------------------------
# Summary
# ------------------------------------------------------------------------------
echo ""
echo "======================================================"
echo " ✅ Deployment complete!"
echo "======================================================"
echo "  Stack:          ${STACK_NAME}"
echo "  S3 Bucket:      ${BUCKET_NAME}"
echo "  CloudFront URL: ${DISTRIBUTION_URL}"
echo "======================================================"
