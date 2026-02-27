# React JS Landing Page Template

**

# 🛎️🛎️ Good news! New & improved [V2](https://github.com/issaafalkattan/react-landing-page-template-2021) is out  

**

---

## 🚀 Live Deployment

**This template is currently deployed on AWS!**

### Live URL
**https://d1173x48ukwxbh.cloudfront.net**

### Deployment Details
- **Stack:** React-Landing-Page-Template-1772189649-stack
- **CloudFront Distribution:** E1UEG3HLX0VGCK
- **Region:** eu-west-1 (Europe - Ireland)
- **Status:** ✅ Live and operational

### Deployment Features
- ✅ Global CDN with CloudFront
- ✅ HTTPS enforced (HTTP/2)
- ✅ Optimized for performance
- ✅ Secure S3 + CloudFront OAC
- ✅ SPA routing support
- ✅ Automatic cache invalidation

---

## Quick Deploy

Deploy your own version to AWS:

```bash
# Automated deployment
./scripts/deploy.sh

# Or manual CDK deployment
yarn build
cd infra && npx cdk deploy
```

**Destroy deployment:**
```bash
./scripts/destroy.sh
```

**View deployment details:**
- See [DEPLOYMENT.md](DEPLOYMENT.md) for complete deployment information
- See [DEPLOYMENT_SUMMARY.md](DEPLOYMENT_SUMMARY.md) for overview
- See [scripts/README.md](scripts/README.md) for automation guide

---

## Original Demo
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

### 4. Deploy to AWS (Optional)
This template includes AWS CDK infrastructure for deployment:

```bash
# Install dependencies
yarn install
cd infra && npm install

# Deploy to AWS
./scripts/deploy.sh
```

The deployment includes:
- **S3** for static file hosting
- **CloudFront** for global CDN
- **CloudFront Functions** for SPA routing
- **Origin Access Control (OAC)** for security
- Automated deployment scripts

See [DEPLOYMENT.md](DEPLOYMENT.md) for detailed deployment instructions and AWS resource information.

---

## Project Structure

```
React-Landing-Page-Template/
├── public/              # Static assets
├── src/                 # React components
├── infra/              # AWS CDK infrastructure
│   ├── lib/            # CDK stack definitions
│   └── bin/            # CDK app entry point
├── scripts/            # Deployment automation
│   ├── deploy.sh       # Automated deployment
│   └── destroy.sh      # Teardown script
├── DEPLOYMENT.md       # Deployment guide
└── README.md          # This file
```

---

## Documentation

- **[DEPLOYMENT.md](DEPLOYMENT.md)** - Complete deployment reference with AWS commands
- **[DEPLOYMENT_SUMMARY.md](DEPLOYMENT_SUMMARY.md)** - Deployment overview and timeline
- **[VALIDATION_REPORT.md](VALIDATION_REPORT.md)** - Deployment validation results
- **[infra/README-DEPLOYMENT.md](infra/README-DEPLOYMENT.md)** - Infrastructure guide
- **[scripts/README.md](scripts/README.md)** - Automation documentation

---

## Like this project?
<a href="https://www.buymeacoffee.com/issaaf">Buy me a coffee ☕️</a>

## Credits
##### Free CSS 
<a href="https://www.free-css.com/assets/files/free-css-templates/preview/page234/interact/">Free-CSS.com </a>

##### Issaaf kattan

---

## License
This project is open source and available under the MIT License.

## Deployment Information
- **Deployment ID:** React-Landing-Page-Template-1772189649
- **Deployed:** 2026-02-27
- **Stack Status:** CREATE_COMPLETE
- **Validation:** 18/18 tests passed ✅
