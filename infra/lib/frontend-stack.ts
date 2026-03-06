import * as cdk from 'aws-cdk-lib';
import { Construct } from 'constructs';
import * as s3 from 'aws-cdk-lib/aws-s3';
import * as cloudfront from 'aws-cdk-lib/aws-cloudfront';
import * as origins from 'aws-cdk-lib/aws-cloudfront-origins';
import * as iam from 'aws-cdk-lib/aws-iam';

/**
 * Frontend deployment stack for React-Landing-Page-Template-1772802500
 *
 * Creates:
 *   - Private S3 bucket for static assets
 *   - CloudFront Origin Access Control (OAC) for secure S3 access
 *   - CloudFront distribution with SPA routing support (404/403 → index.html)
 *   - CloudFront Function for URL rewrites (trailing-slash / extensionless paths)
 */
export class FrontendStack extends cdk.Stack {
  /** The CloudFront distribution URL (https://xxxxx.cloudfront.net) */
  public readonly distributionUrl: string;
  /** The S3 bucket name, used for asset uploads */
  public readonly bucketName: string;
  /** The CloudFront distribution ID, used for cache invalidation */
  public readonly distributionId: string;

  constructor(scope: Construct, id: string, props?: cdk.StackProps) {
    super(scope, id, props);

    // -------------------------------------------------------------------------
    // S3 Bucket — private, versioned, no public access
    // -------------------------------------------------------------------------
    const bucket = new s3.Bucket(this, 'FrontendBucket', {
      bucketName: 'react-landing-page-template-1772802500',
      blockPublicAccess: s3.BlockPublicAccess.BLOCK_ALL,
      encryption: s3.BucketEncryption.S3_MANAGED,
      versioned: true,
      removalPolicy: cdk.RemovalPolicy.DESTROY,
      autoDeleteObjects: true,
    });

    // -------------------------------------------------------------------------
    // CloudFront Function — SPA URL rewrite
    // Rewrites extensionless paths and directory paths to serve index.html
    // so that client-side routing works correctly (e.g. /about → /index.html)
    // -------------------------------------------------------------------------
    const urlRewriteFunction = new cloudfront.Function(this, 'UrlRewriteFunction', {
      functionName: 'spa-url-rewrite-react-landing-page-template-1772802500',
      comment: 'SPA URL rewrite for React Landing Page Template — routes all paths without a file extension to index.html',
      code: cloudfront.FunctionCode.fromInline(`
function handler(event) {
  var request = event.request;
  var uri = request.uri;

  // If the URI has a file extension, serve it as-is (JS, CSS, images, etc.)
  if (uri.match(/\\.[a-zA-Z0-9]+$/)) {
    return request;
  }

  // Rewrite root or extensionless paths to index.html for SPA routing
  request.uri = '/index.html';
  return request;
}
      `),
      runtime: cloudfront.FunctionRuntime.JS_2_0,
    });

    // -------------------------------------------------------------------------
    // Origin Access Control — restricts S3 to CloudFront only (no public S3)
    // -------------------------------------------------------------------------
    const oac = new cloudfront.S3OriginAccessControl(this, 'OAC', {
      originAccessControlName: 'react-landing-page-template-1772802500-oac',
      description: 'OAC for React Landing Page Template 1772802500',
      signing: cloudfront.Signing.SIGV4_NO_OVERRIDE,
    });

    // -------------------------------------------------------------------------
    // CloudFront Distribution
    // -------------------------------------------------------------------------
    const distribution = new cloudfront.Distribution(this, 'FrontendDistribution', {
      comment: 'React-Landing-Page-Template-1772802500',
      defaultRootObject: 'index.html',
      priceClass: cloudfront.PriceClass.PRICE_CLASS_100,
      httpVersion: cloudfront.HttpVersion.HTTP2_AND_3,
      minimumProtocolVersion: cloudfront.SecurityPolicyProtocol.TLS_V1_2_2021,

      defaultBehavior: {
        origin: origins.S3BucketOrigin.withOriginAccessControl(bucket, {
          originAccessControl: oac,
        }),
        viewerProtocolPolicy: cloudfront.ViewerProtocolPolicy.REDIRECT_TO_HTTPS,
        cachePolicy: cloudfront.CachePolicy.CACHING_OPTIMIZED,
        allowedMethods: cloudfront.AllowedMethods.ALLOW_GET_HEAD_OPTIONS,
        compress: true,
        functionAssociations: [
          {
            function: urlRewriteFunction,
            eventType: cloudfront.FunctionEventType.VIEWER_REQUEST,
          },
        ],
      },

      // SPA routing: return index.html on 403/404 so React Router handles the path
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
    });

    // -------------------------------------------------------------------------
    // Bucket policy — allow CloudFront OAC to read objects
    // -------------------------------------------------------------------------
    bucket.addToResourcePolicy(
      new iam.PolicyStatement({
        sid: 'AllowCloudFrontServicePrincipal',
        effect: iam.Effect.ALLOW,
        principals: [new iam.ServicePrincipal('cloudfront.amazonaws.com')],
        actions: ['s3:GetObject'],
        resources: [bucket.arnForObjects('*')],
        conditions: {
          StringEquals: {
            'AWS:SourceArn': `arn:aws:cloudfront::${this.account}:distribution/${distribution.distributionId}`,
          },
        },
      })
    );

    // -------------------------------------------------------------------------
    // Stack outputs
    // -------------------------------------------------------------------------
    this.distributionUrl = `https://${distribution.distributionDomainName}`;
    this.bucketName = bucket.bucketName;
    this.distributionId = distribution.distributionId;

    new cdk.CfnOutput(this, 'DistributionUrl', {
      value: this.distributionUrl,
      description: 'CloudFront distribution URL',
      exportName: 'React-Landing-Page-Template-1772802500-DistributionUrl',
    });

    new cdk.CfnOutput(this, 'BucketName', {
      value: this.bucketName,
      description: 'S3 bucket name for asset uploads',
      exportName: 'React-Landing-Page-Template-1772802500-BucketName',
    });

    new cdk.CfnOutput(this, 'DistributionId', {
      value: this.distributionId,
      description: 'CloudFront distribution ID for cache invalidation',
      exportName: 'React-Landing-Page-Template-1772802500-DistributionId',
    });
  }
}
