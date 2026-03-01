# Quick Start Guide

## 🚀 Deploy in 3 Steps

```bash
# 1. Clone and navigate
cd React-Landing-Page-Template

# 2. Deploy everything
./scripts/deploy.sh

# 3. Visit your app
# URL will be shown at the end (e.g., https://d123abc.cloudfront.net)
```

---

## 📝 Common Commands

| Task | Command | Time |
|------|---------|------|
| **Full deployment** | `./scripts/deploy.sh` | ~15 min |
| **Update code only** | `./scripts/update.sh` | ~3 min |
| **Check status** | `./scripts/status.sh` | instant |
| **Delete everything** | `./scripts/destroy.sh` | ~15 min |

---

## 🔑 Prerequisites

Before running scripts, ensure:

```bash
# Check Node.js
node --version  # v14+

# Check AWS CLI
aws --version

# Check AWS credentials
aws sts get-caller-identity
```

If missing, install:
- Node.js: https://nodejs.org
- AWS CLI: https://aws.amazon.com/cli/
- Configure AWS: `aws configure`

---

## 🎯 Typical Workflows

### First Deployment
```bash
./scripts/deploy.sh
./scripts/status.sh
```

### Making Changes
```bash
# Edit React code
vim src/App.js

# Quick redeploy
./scripts/update.sh
```

### Check Deployment
```bash
./scripts/status.sh
```

### Clean Up
```bash
./scripts/destroy.sh
```

---

## 🔧 Customization

### Use Custom Deployment ID
```bash
export DEPLOYMENT_ID="my-app-prod"
./scripts/deploy.sh
```

### Use Different Region
```bash
export AWS_DEFAULT_REGION="eu-west-1"
./scripts/deploy.sh
```

---

## 📊 What Gets Created

- ✅ S3 bucket (private, encrypted)
- ✅ CloudFront distribution (global CDN)
- ✅ CloudFormation stack
- ✅ CloudFront function (URL rewriting)
- ✅ Cache policy (optimized for React)

---

## 💰 Costs

**Light usage:** ~$2-5/month
- S3 storage: ~$0.50
- CloudFront: ~$1-5
- Free tier eligible

---

## 🆘 Troubleshooting

**Permission denied:**
```bash
chmod +x scripts/*.sh
```

**AWS credentials error:**
```bash
aws configure
```

**Build fails:**
```bash
npm install
npm run build
```

**Check deployment:**
```bash
./scripts/status.sh
```

---

## 📖 Full Documentation

See `scripts/README.md` for complete documentation.
