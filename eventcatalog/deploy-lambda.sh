#!/bin/bash

# EventCatalog AWS Lambda Deployment Script
# This script prepares EventCatalog for AWS Lambda deployment

set -e

PROJECT_NAME=${1:-"my-eventcatalog"}
LAMBDA_FUNCTION_NAME=${2:-"eventcatalog-lambda"}

echo "🚀 Preparing EventCatalog for AWS Lambda deployment..."

# Check if project exists
if [ ! -d "$PROJECT_NAME" ]; then
    echo "❌ Project directory '$PROJECT_NAME' not found"
    echo "Usage: ./deploy-lambda.sh <project-name> [lambda-function-name]"
    exit 1
fi

cd "$PROJECT_NAME"

# Install dependencies
echo "📦 Installing dependencies..."
npm install

# Build the static site
echo "🔨 Building static site..."
npm run build

# Check if build was successful
if [ ! -d "dist" ]; then
    echo "❌ Build failed - no dist directory found"
    exit 1
fi

# Create Lambda handler
echo "📝 Creating Lambda handler..."
cat > lambda-handler.js << 'HANDLER_EOF'
const AWS = require('aws-sdk');
const fs = require('fs');
const path = require('path');

// Load static files into memory
const staticFiles = {};

function loadStaticFiles() {
    const distPath = path.join(__dirname, 'dist');
    
    function loadDirectory(dirPath, urlPath = '') {
        const items = fs.readdirSync(dirPath);
        
        for (const item of items) {
            const fullPath = path.join(dirPath, item);
            const itemUrlPath = path.join(urlPath, item);
            
            if (fs.statSync(fullPath).isDirectory()) {
                loadDirectory(fullPath, itemUrlPath);
            } else {
                const content = fs.readFileSync(fullPath);
                const contentType = getContentType(item);
                
                staticFiles[`/${itemUrlPath}`] = {
                    content: content,
                    contentType: contentType,
                    isBinary: isBinaryFile(item)
                };
            }
        }
    }
    
    loadDirectory(distPath);
}

function getContentType(filename) {
    const ext = path.extname(filename).toLowerCase();
    const types = {
        '.html': 'text/html',
        '.css': 'text/css',
        '.js': 'application/javascript',
        '.json': 'application/json',
        '.png': 'image/png',
        '.jpg': 'image/jpeg',
        '.jpeg': 'image/jpeg',
        '.gif': 'image/gif',
        '.svg': 'image/svg+xml',
        '.ico': 'image/x-icon',
        '.woff': 'font/woff',
        '.woff2': 'font/woff2',
        '.ttf': 'font/ttf',
        '.eot': 'application/vnd.ms-fontobject'
    };
    return types[ext] || 'application/octet-stream';
}

function isBinaryFile(filename) {
    const ext = path.extname(filename).toLowerCase();
    const binaryExts = ['.png', '.jpg', '.jpeg', '.gif', '.svg', '.ico', '.woff', '.woff2', '.ttf', '.eot'];
    return binaryExts.includes(ext);
}

// Load static files on cold start
loadStaticFiles();

exports.handler = async (event) => {
    try {
        const requestPath = event.path || event.rawPath || '/';
        const normalizedPath = requestPath === '/' ? '/index.html' : requestPath;
        
        // Check if file exists
        if (staticFiles[normalizedPath]) {
            const file = staticFiles[normalizedPath];
            
            return {
                statusCode: 200,
                headers: {
                    'Content-Type': file.contentType,
                    'Cache-Control': 'public, max-age=31536000', // 1 year cache
                    'Access-Control-Allow-Origin': '*'
                },
                body: file.isBinary ? 
                    Buffer.from(file.content).toString('base64') : 
                    file.content.toString(),
                isBase64Encoded: file.isBinary
            };
        }
        
        // For SPA routing, serve index.html
        if (staticFiles['/index.html']) {
            const indexFile = staticFiles['/index.html'];
            return {
                statusCode: 200,
                headers: {
                    'Content-Type': 'text/html',
                    'Cache-Control': 'no-cache'
                },
                body: indexFile.content.toString()
            };
        }
        
        // File not found
        return {
            statusCode: 404,
            headers: {
                'Content-Type': 'text/plain'
            },
            body: 'Not Found'
        };
        
    } catch (error) {
        console.error('Error:', error);
        return {
            statusCode: 500,
            headers: {
                'Content-Type': 'text/plain'
            },
            body: 'Internal Server Error'
        };
    }
};
HANDLER_EOF

# Create package.json for Lambda
cat > package-lambda.json << 'PACKAGE_EOF'
{
  "name": "eventcatalog-lambda",
  "version": "1.0.0",
  "description": "EventCatalog Lambda function",
  "main": "lambda-handler.js",
  "dependencies": {
    "aws-sdk": "^2.1691.0"
  },
  "scripts": {
    "deploy": "aws lambda update-function-code --function-name $LAMBDA_FUNCTION_NAME --zip-file fileb://eventcatalog-lambda.zip"
  }
}
PACKAGE_EOF

# Create deployment package
echo "📦 Creating deployment package..."
zip -r eventcatalog-lambda.zip dist/ lambda-handler.js package-lambda.json

echo "✅ Lambda deployment package created!"
echo "📁 Package: eventcatalog-lambda.zip"
echo ""
echo "🚀 Next steps:"
echo "1. Create Lambda function:"
echo "   aws lambda create-function \\"
echo "     --function-name $LAMBDA_FUNCTION_NAME \\"
echo "     --runtime nodejs18.x \\"
echo "     --role arn:aws:iam::YOUR_ACCOUNT:role/lambda-execution-role \\"
echo "     --handler lambda-handler.handler \\"
echo "     --zip-file fileb://eventcatalog-lambda.zip"
echo ""
echo "2. Set up API Gateway:"
echo "   - Create REST API"
echo "   - Create resource with proxy integration"
echo "   - Deploy to stage"
echo ""
echo "3. Update function code:"
echo "   npm run deploy"
