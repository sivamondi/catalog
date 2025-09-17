# EventCatalog AWS Lambda Deployment Guide

This guide covers how to deploy EventCatalog to AWS Lambda using different approaches.

## 🚫 Why Docker Won't Work for Lambda

AWS Lambda has specific constraints that make Docker unsuitable:
- **No long-running processes** (15-minute max execution)
- **Cold start performance issues**
- **Not designed for web servers**
- **Limited memory and CPU**

## ✅ Recommended AWS Lambda Approaches

### Option 1: Static Site + Lambda@Edge (Best Performance)

This approach uses Lambda@Edge to serve static content with excellent performance.

#### Architecture:
```
User Request → CloudFront → Lambda@Edge → S3 (Static Files)
```

#### Steps:

1. **Build static site**:
   ```bash
   ./deploy-lambda.sh my-catalog
   ```

2. **Upload to S3**:
   ```bash
   aws s3 sync my-catalog/dist/ s3://your-bucket-name --delete
   ```

3. **Create Lambda@Edge function**:
   ```bash
   aws lambda create-function \
     --function-name eventcatalog-edge \
     --runtime nodejs18.x \
     --role arn:aws:iam::YOUR_ACCOUNT:role/lambda-execution-role \
     --handler lambda-handler.handler \
     --zip-file fileb://eventcatalog-lambda.zip
   ```

4. **Set up CloudFront distribution**:
   - Origin: S3 bucket
   - Behavior: Use Lambda@Edge for origin requests
   - Cache policy: CachingOptimized

### Option 2: Serverless Framework (Easiest)

#### Prerequisites:
```bash
npm install -g serverless
npm install serverless-offline
```

#### Steps:

1. **Create project**:
   ```bash
   ./create-local-eventcatalog.js my-lambda-catalog
   cd my-lambda-catalog
   ```

2. **Install serverless**:
   ```bash
   npm install serverless serverless-offline
   ```

3. **Deploy**:
   ```bash
   serverless deploy
   ```

4. **Local testing**:
   ```bash
   serverless offline
   ```

### Option 3: AWS CDK (Most Flexible)

#### Prerequisites:
```bash
npm install -g aws-cdk
cdk init app --language typescript
```

#### Steps:

1. **Install dependencies**:
   ```bash
   npm install aws-cdk-lib constructs
   ```

2. **Deploy**:
   ```bash
   cdk deploy
   ```

## 🏗️ Architecture Comparison

| Approach | Cost | Performance | Complexity | Use Case |
|----------|------|-------------|------------|----------|
| **Lambda@Edge** | Low | Excellent | Medium | Global distribution |
| **Serverless** | Medium | Good | Low | Quick deployment |
| **CDK** | Medium | Good | High | Complex requirements |
| **S3 + CloudFront** | Very Low | Excellent | Low | Static only |

## 📊 Performance Considerations

### Cold Start Optimization:
```javascript
// lambda-handler.js
const AWS = require('aws-sdk');

// Initialize outside handler
const s3 = new AWS.S3();
const staticFiles = {};

// Load files on cold start
function loadStaticFiles() {
    // Load critical files into memory
    staticFiles['/index.html'] = fs.readFileSync('./dist/index.html');
    staticFiles['/main.js'] = fs.readFileSync('./dist/main.js');
    // ... load other critical files
}

// Load on module initialization
loadStaticFiles();
```

### Memory Optimization:
```javascript
// Only load files when needed
function getFile(path) {
    if (staticFiles[path]) {
        return staticFiles[path];
    }
    
    // Load from S3 if not in memory
    return s3.getObject({
        Bucket: 'your-bucket',
        Key: path.substring(1)
    }).promise();
}
```

## 🔧 Configuration Examples

### Environment Variables:
```bash
# .env
NODE_ENV=production
S3_BUCKET=your-eventcatalog-bucket
CLOUDFRONT_DISTRIBUTION_ID=E1234567890
```

### Lambda Configuration:
```yaml
# serverless.yml
provider:
  environment:
    NODE_ENV: production
    S3_BUCKET: ${self:custom.bucketName}
  memorySize: 512
  timeout: 30
  runtime: nodejs18.x
```

## 🚀 Deployment Scripts

### Automated Deployment:
```bash
#!/bin/bash
# deploy-to-lambda.sh

PROJECT_NAME=$1
FUNCTION_NAME=$2

# Build static site
./deploy-lambda.sh $PROJECT_NAME

# Deploy to Lambda
aws lambda update-function-code \
  --function-name $FUNCTION_NAME \
  --zip-file fileb://eventcatalog-lambda.zip

# Update CloudFront
aws cloudfront create-invalidation \
  --distribution-id YOUR_DISTRIBUTION_ID \
  --paths "/*"

echo "✅ Deployment complete!"
```

### CI/CD Integration:
```yaml
# .github/workflows/deploy.yml
name: Deploy to Lambda
on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v3
    
    - name: Setup Node.js
      uses: actions/setup-node@v3
      with:
        node-version: '18'
        
    - name: Install dependencies
      run: npm install
      
    - name: Build EventCatalog
      run: npm run build:bin
      
    - name: Build static site
      run: ./deploy-lambda.sh my-catalog
      
    - name: Deploy to Lambda
      run: |
        aws lambda update-function-code \
          --function-name ${{ secrets.LAMBDA_FUNCTION_NAME }} \
          --zip-file fileb://eventcatalog-lambda.zip
```

## 💰 Cost Optimization

### Lambda@Edge Pricing:
- **Requests**: $0.0075 per 10,000 requests
- **Compute**: $0.00000625 per GB-second
- **Data Transfer**: $0.085 per GB

### S3 + CloudFront:
- **S3 Storage**: $0.023 per GB/month
- **CloudFront**: $0.085 per GB (first 10TB)
- **Requests**: $0.0075 per 10,000 requests

### Cost Comparison (per month):
- **1M requests, 100GB transfer**:
  - Lambda@Edge: ~$8.50
  - S3 + CloudFront: ~$8.50
  - Serverless: ~$15.00

## 🔒 Security Considerations

### IAM Roles:
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject"
      ],
      "Resource": "arn:aws:s3:::your-bucket/*"
    }
  ]
}
```

### CORS Configuration:
```javascript
// lambda-handler.js
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization'
};
```

## 🚨 Troubleshooting

### Common Issues:

1. **Cold Start Timeout**:
   - Increase memory allocation
   - Optimize initialization code
   - Use provisioned concurrency

2. **Memory Issues**:
   - Reduce bundle size
   - Use S3 for large files
   - Implement lazy loading

3. **CORS Errors**:
   - Configure proper CORS headers
   - Check API Gateway settings
   - Verify CloudFront configuration

### Monitoring:
```javascript
// Add CloudWatch logging
console.log('Request:', JSON.stringify(event));
console.log('Response:', JSON.stringify(response));
```

## 🎯 Recommended Approach

For most use cases, I recommend:

1. **Development**: Use `"file:.."` approach locally
2. **Staging**: Use Serverless Framework for quick testing
3. **Production**: Use S3 + CloudFront + Lambda@Edge for best performance

This gives you the best balance of performance, cost, and maintainability for AWS Lambda deployment.
