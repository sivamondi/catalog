#!/bin/bash

# EventCatalog Installation Script for Teams
# This script installs EventCatalog locally for team use

set -e

echo "🚀 Installing EventCatalog for team use..."

# Check if we're in the right directory
if [ ! -f "package.json" ] || [ ! -f "create-local-eventcatalog.js" ]; then
    echo "❌ Please run this script from the EventCatalog root directory"
    exit 1
fi

# Check if pnpm is available
if ! command -v pnpm &> /dev/null; then
    echo "❌ pnpm is not installed. Please install pnpm first."
    echo "   You can install it with: npm install -g pnpm"
    exit 1
fi

# Install dependencies
echo "📦 Installing dependencies from internal registry..."
pnpm install

# Build the core package
echo "🔨 Building EventCatalog core..."
pnpm run build:bin

# Create a symlink for global access (optional)
if [ -w "/usr/local/bin" ]; then
    echo "🔗 Creating global symlink..."
    ln -sf "$(pwd)/create-local-eventcatalog.js" /usr/local/bin/create-eventcatalog-local
    echo "✅ You can now use 'create-eventcatalog-local <project-name>' from anywhere"
else
    echo "⚠️  Cannot create global symlink (permission denied)"
    echo "   You can still use './create-local-eventcatalog.js <project-name>' from this directory"
fi

echo ""
echo "✅ EventCatalog installation complete!"
echo ""
echo "📋 Next steps:"
echo "   1. Create a new catalog: ./create-local-eventcatalog.js <project-name>"
echo "   2. Or run the example: pnpm run start:catalog"
echo ""
echo "📖 Read README-LOCAL-SETUP.md for detailed usage instructions"
