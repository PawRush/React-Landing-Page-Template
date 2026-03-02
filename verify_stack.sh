#!/bin/bash
set -e

echo "=================================================="
echo "CDK Stack Verification Script"
echo "=================================================="
echo ""

echo "1. Checking deployment ID configuration..."
DEPLOYMENT_ID=$(grep "const deploymentId" infra/bin/infra.ts | cut -d"'" -f2)
echo "   Deployment ID: $DEPLOYMENT_ID"
echo ""

echo "2. Verifying TypeScript compilation..."
cd infra
npm run build > /dev/null 2>&1
if [ $? -eq 0 ]; then
    echo "   ✅ TypeScript compiled successfully"
else
    echo "   ❌ TypeScript compilation failed"
    exit 1
fi
echo ""

echo "3. Checking CDK context and configuration..."
if [ -f "cdk.json" ]; then
    echo "   ✅ cdk.json found"
else
    echo "   ❌ cdk.json not found"
    exit 1
fi
echo ""

echo "4. Verifying frontend-stack.ts components..."
STACK_FILE="lib/frontend-stack.ts"
if grep -q "S3BucketOrigin.withOriginAccessControl" "$STACK_FILE"; then
    echo "   ✅ Origin Access Control configured"
else
    echo "   ⚠️  Origin Access Control not found"
fi

if grep -q "cloudfront.Function" "$STACK_FILE"; then
    echo "   ✅ CloudFront Function for URL rewriting"
else
    echo "   ⚠️  CloudFront Function not found"
fi

if grep -q "ResponseHeadersPolicy" "$STACK_FILE"; then
    echo "   ✅ Security headers policy configured"
else
    echo "   ⚠️  Security headers not found"
fi

if grep -q "BucketDeployment" "$STACK_FILE"; then
    echo "   ✅ S3 deployment automation configured"
else
    echo "   ⚠️  S3 deployment not found"
fi
echo ""

echo "5. Checking stack outputs..."
if grep -q "CfnOutput" "$STACK_FILE"; then
    echo "   ✅ Stack outputs configured"
    OUTPUTS=$(grep -c "new cdk.CfnOutput" "$STACK_FILE")
    echo "   Total outputs: $OUTPUTS"
else
    echo "   ⚠️  No outputs configured"
fi
echo ""

echo "6. Stack configuration summary..."
echo "   Stack Name: ${DEPLOYMENT_ID}-Stack"
echo "   Bucket Name: ${DEPLOYMENT_ID}-website (lowercase)"
echo "   Framework: Create-React-App"
echo "   Build Path: ../../build"
echo ""

echo "=================================================="
echo "✅ Stack verification complete!"
echo "=================================================="
