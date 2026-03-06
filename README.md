# React JS Landing Page Template

**

# 🛎️🛎️ Good news! New & improved [V2](https://github.com/issaafalkattan/react-landing-page-template-2021) is out  

**


### <a href="https://react-landing-page-template-93ne.vercel.app/">LIVE DEMO</a> 

## Description
This is a ReactJS based landing page template, fit for a startup company/service with a one page view. The design is inspired by a template from <a href="https://www.free-css.com/assets/files/free-css-templates/preview/page234/interact/">Free-CSS.com </a>
All 'visual' data can be easily modified by changing the data.json file.

## Make it Yours!
### 1. Preps
You will need to have <a href="https://nodejs.org/">Node JS</a> installed on your pc. 

### 2. Clone Files
After cloning the files, you will have to run ```yarn``` followed by ```yarn start``` in the CLI
### 3. Add your own data 
Change the data in the ```data.json``` file as well as add any images to ```public/img/```
You can also change styles by modifying the ```public/css``` files.
If you need the contact form to work, you also need to create an EmailJS account, and modify the ```src/components/contact.jsx``` file to replace your own service ID, template ID and Public Key

## Like this project?
<a href="https://www.buymeacoffee.com/issaaf">Buy my a coffee ☕️</a>

## Credits
##### Free CSS 
<a href="https://www.free-css.com/assets/files/free-css-templates/preview/page234/interact/">Free-CSS.com </a>

##### Issaaf kattan

---

## 🚀 Deployment

This project is deployed to AWS (S3 + CloudFront) via AWS CDK.

### Live URL

**https://d2vx8woe2q2l0z.cloudfront.net**

### AWS Resources

| Resource | Value |
|---|---|
| **CloudFormation Stack** | `React-Landing-Page-Template-1772802500` |
| **S3 Bucket** | `react-landing-page-template-1772802500` |
| **CloudFront Distribution ID** | `EEUTL393O8QL7` |
| **AWS Region** | `us-east-1` |

### Deploy Command

```bash
# Build and deploy to S3 + CloudFront
npm run build

# Sync hashed assets (immutable, long-lived cache)
aws s3 sync build/ s3://react-landing-page-template-1772802500/ \
  --delete \
  --exclude "index.html" --exclude "*.json" \
  --cache-control "public, max-age=31536000, immutable"

# Sync entry points (always revalidated)
aws s3 sync build/ s3://react-landing-page-template-1772802500/ \
  --exclude "*" \
  --include "index.html" --include "*.json" \
  --cache-control "no-cache, no-store, must-revalidate"

# Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id EEUTL393O8QL7 \
  --paths "/*"
```

> See [DEPLOYMENT.md](./DEPLOYMENT.md) for full deployment details, infrastructure overview, and teardown instructions.
