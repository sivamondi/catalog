#!/bin/bash

# EventCatalog Local Setup Script
# This script sets up EventCatalog for local use without external package access

set -e

echo "🚀 Setting up EventCatalog for local use..."

# Check if pnpm is available
if ! command -v pnpm &> /dev/null; then
    echo "❌ pnpm is not installed. Please install pnpm first."
    echo "   You can install it with: npm install -g pnpm"
    exit 1
fi

# Install dependencies
echo "📦 Installing dependencies..."
pnpm install

# Build the core package
echo "�� Building EventCatalog core..."
pnpm run build:bin

# Create a global script for creating new catalogs
echo "📝 Creating global create script..."

# Create a wrapper script that can be used globally
cat > create-eventcatalog-local << 'SCRIPT_EOF'
#!/bin/bash
# Global wrapper for creating EventCatalog projects locally

# Find the EventCatalog installation directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EVENTCATALOG_DIR="$(dirname "$SCRIPT_DIR")"

if [ ! -f "$EVENTCATALOG_DIR/create-local-eventcatalog.js" ]; then
    echo "❌ EventCatalog not found at: $EVENTCATALOG_DIR"
    echo "   Please run this script from the EventCatalog directory"
    exit 1
fi

# Run the create script
node "$EVENTCATALOG_DIR/create-local-eventcatalog.js" "$@"
SCRIPT_EOF

chmod +x create-eventcatalog-local

echo "✅ EventCatalog setup complete!"
echo ""
echo "📋 Usage:"
echo "   To create a new catalog: ./create-eventcatalog-local <project-name>"
echo "   To run the example catalog: pnpm run start:catalog"
echo ""
echo "📁 Example:"
echo "   ./create-eventcatalog-local my-company-catalog"
echo "   cd my-company-catalog"
echo "   npm install"
echo "   npm run dev"
echo ""
echo "🌐 The catalog will be available at: http://localhost:3000"
