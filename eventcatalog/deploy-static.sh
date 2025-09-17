#!/bin/bash

# EventCatalog Static Deployment Script
# This script builds a static version of EventCatalog for production deployment

set -e

PROJECT_NAME=${1:-"my-eventcatalog"}
BUILD_DIR="dist"

echo "🚀 Building EventCatalog for production deployment..."

# Check if project exists
if [ ! -d "$PROJECT_NAME" ]; then
    echo "❌ Project directory '$PROJECT_NAME' not found"
    echo "Usage: ./deploy-static.sh <project-name>"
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
if [ ! -d "$BUILD_DIR" ]; then
    echo "❌ Build failed - no dist directory found"
    exit 1
fi

echo "✅ Static build complete!"
echo "📁 Build output: $PROJECT_NAME/$BUILD_DIR"
echo ""
echo "🌐 Deploy options:"
echo "   - Upload the '$BUILD_DIR' folder to any static hosting service"
echo "   - Examples: AWS S3, Netlify, Vercel, GitHub Pages, etc."
echo ""
echo "📋 Build contents:"
ls -la "$BUILD_DIR"
