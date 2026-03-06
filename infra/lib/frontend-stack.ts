import * as cdk from 'aws-cdk-lib';
import { Construct } from 'constructs';
import * as s3 from 'aws-cdk-lib/aws-s3';
import * as cloudfront from 'aws-cdk-lib/aws-cloudfront';
import * as origins from 'aws-cdk-lib/aws-cloudfront-origins';

export class FrontendStack extends cdk.Stack {
  public readonly bucketName: cdk.CfnOutput;
  public readonly distributionUrl: cdk.CfnOutput;
  public readonly distributionId: cdk.CfnOutput;

  constructor(scope: Construct, id: string, props?: cdk.StackProps) {
    super(scope, id, props);

    // S3 bucket for static assets — private, accessed only via CloudFront OAC
    const siteBucket = new s3.Bucket(this, 'SiteBucket', {
      bucketName: `react-landing-page-template-1772787880`,
      blockPublicAccess: s3.BlockPublicAccess.BLOCK_ALL,
      encryption: s3.BucketEncryption.S3_MANAGED,
      versioned: false,
      removalPolicy: cdk.RemovalPolicy.DESTROY,
      autoDeleteObjects: true,
    });

    // CloudFront Function for SPA URL rewriting (Create React App)
    // Rewrites paths without a file extension to /index.html
    // e.g. /about  -> /index.html
    //      /a/b/c  -> /index.html
    //      /main.js -> /main.js (passthrough)
    const spaRewriteFunction = new cloudfront.Function(this, 'SpaRewriteFunction', {
      functionName: `spa-rewrite-React-Landing-Page-Template-1772787880`,
      comment: 'Rewrite SPA routes to index.html for create-react-app',
      runtime: cloudfront.FunctionRuntime.JS_2_0,
      code: cloudfront.FunctionCode.fromInline(`
async function handler(event) {
  var request = event.request;
  var uri = request.uri;

  // Pass through requests that look like files (have an extension)
  if (/\\.[a-zA-Z0-9]+$/.test(uri)) {
    return request;
  }

  // Rewrite all other paths (SPA routes) to index.html
  request.uri = '/index.html';
  return request;
}
      `.trim()),
    });

    // CloudFront Origin Access Control for S3
    const oac = new cloudfront.S3OriginAccessControl(this, 'OAC', {
      description: 'OAC for React Landing Page Template',
    });

    // CloudFront distribution
    const distribution = new cloudfront.Distribution(this, 'SiteDistribution', {
      comment: `React-Landing-Page-Template-1772787880`,
      defaultRootObject: 'index.html',
      defaultBehavior: {
        origin: origins.S3BucketOrigin.withOriginAccessControl(siteBucket, {
          originAccessControl: oac,
        }),
        viewerProtocolPolicy: cloudfront.ViewerProtocolPolicy.REDIRECT_TO_HTTPS,
        cachePolicy: cloudfront.CachePolicy.CACHING_OPTIMIZED,
        allowedMethods: cloudfront.AllowedMethods.ALLOW_GET_HEAD_OPTIONS,
        compress: true,
        functionAssociations: [
          {
            function: spaRewriteFunction,
            eventType: cloudfront.FunctionEventType.VIEWER_REQUEST,
          },
        ],
      },
      errorResponses: [
        {
          httpStatus: 403,
          responseHttpStatus: 200,
          responsePagePath: '/index.html',
          ttl: cdk.Duration.seconds(0),
        },
        {
          httpStatus: 404,
          responseHttpStatus: 200,
          responsePagePath: '/index.html',
          ttl: cdk.Duration.seconds(0),
        },
      ],
      priceClass: cloudfront.PriceClass.PRICE_CLASS_100,
    });

    // Outputs
    this.bucketName = new cdk.CfnOutput(this, 'BucketName', {
      value: siteBucket.bucketName,
      description: 'S3 bucket for static assets',
      exportName: `React-Landing-Page-Template-1772787880-BucketName`,
    });

    this.distributionUrl = new cdk.CfnOutput(this, 'DistributionUrl', {
      value: `https://${distribution.distributionDomainName}`,
      description: 'CloudFront distribution URL',
      exportName: `React-Landing-Page-Template-1772787880-DistributionUrl`,
    });

    this.distributionId = new cdk.CfnOutput(this, 'DistributionId', {
      value: distribution.distributionId,
      description: 'CloudFront distribution ID',
      exportName: `React-Landing-Page-Template-1772787880-DistributionId`,
    });
  }
}
