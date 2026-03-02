# React JS Landing Page Template

**

# 🛎️🛎️ Good news! New & improved [V2](https://github.com/issaafalkattan/react-landing-page-template-2021) is out  

**


### <a href="https://react-landing-page-template-93ne.vercel.app/">LIVE DEMO</a> 

## Description
This is a ReactJS based landing page template, fit for a startup company/service with a one page view. The design is inspired by a template from <a href="https://www.free-css.com/assets/files/free-css-templates/preview/page234/interact/">Free-CSS.com </a>
All 'visual' data can be easily modified by changing the data.json file.

## Deployment

### 🌐 Live AWS Deployment

This application is deployed on AWS using CloudFront and S3:

**Live URL**: [https://d2g8r9rd5k5ekr.cloudfront.net](https://d2g8r9rd5k5ekr.cloudfront.net)

**Stack Information**:
- **Deployment ID**: `React-Landing-Page-Template-1772444667`
- **Stack Name**: `React-Landing-Page-Template-1772444667-Stack`
- **Region**: `eu-west-1` (Ireland)
- **Status**: ✅ Deployed and Operational

### Deploy to AWS

To deploy this application to your own AWS account:

```bash
# Clone the repository
git clone <repository-url>
cd React-Landing-Page-Template

# Install dependencies
npm install

# Build the application
npm run build

# Initialize CDK (first time only)
cd cdk
npm install
cdk bootstrap

# Deploy to AWS (requires AWS credentials configured)
cd ..
./scripts/deploy.sh
```

The deployment process will:
- ✅ Build the React application
- ✅ Create AWS infrastructure using CDK (S3, CloudFront, IAM roles)
- ✅ Deploy the built application to S3
- ✅ Configure CloudFront for global CDN
- ✅ Provide a CloudFront HTTPS URL for access

**Requirements**:
- AWS CLI configured with valid credentials
- Node.js and npm installed
- AWS CDK installed (`npm install -g aws-cdk`)

**Deployment Time**: ~5-10 minutes

### Quick Deploy Commands

```bash
# Full deployment
npm install && npm run build && cd cdk && cdk deploy --require-approval never

# Update existing deployment
npm run build && aws s3 sync build/ s3://react-landing-page-template-1772444667-website/ --delete

# Invalidate CloudFront cache (after update)
aws cloudfront create-invalidation --distribution-id E3EK42MDZZKYR6 --paths "/*"
```

### Deployment Documentation

For comprehensive deployment information, including:
- Complete stack outputs
- 32 operational commands
- Troubleshooting guide
- Security configuration
- Cost estimation
- Maintenance procedures

See [DEPLOYMENT.md](./DEPLOYMENT.md)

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
