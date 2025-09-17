#!/bin/bash

# Create a self-contained EventCatalog package for production
# This packages everything needed to run EventCatalog without the source code

set -e

PACKAGE_NAME=${1:-"eventcatalog-production"}
VERSION=${2:-"2.56.2"}

echo "📦 Creating production package: $PACKAGE_NAME"

# Create package directory
mkdir -p "$PACKAGE_NAME"
cd "$PACKAGE_NAME"

# Create package.json for production
cat > package.json << 'PACKAGE_EOF'
{
  "name": "@eventcatalog/core-production",
  "version": "VERSION_PLACEHOLDER",
  "description": "EventCatalog core package for production deployment",
  "type": "module",
  "main": "dist/eventcatalog.js",
  "bin": {
    "eventcatalog": "bin/eventcatalog.js"
  },
  "scripts": {
    "dev": "node dist/eventcatalog.js dev",
    "build": "node dist/eventcatalog.js build",
    "generate": "node dist/eventcatalog.js generate",
    "preview": "node dist/eventcatalog.js preview"
  },
  "dependencies": {
    "@ai-sdk/anthropic": "^1.2.11",
    "@ai-sdk/google": "^1.2.17",
    "@ai-sdk/openai": "^1.3.16",
    "@astrojs/markdown-remark": "^6.3.6",
    "@astrojs/mdx": "^4.3.5",
    "@astrojs/node": "^9.4.3",
    "@astrojs/react": "^4.3.1",
    "@astrojs/rss": "^4.0.12",
    "@astrojs/tailwind": "^6.0.2",
    "@asyncapi/avro-schema-parser": "^3.0.24",
    "@asyncapi/parser": "^3.4.0",
    "@asyncapi/react-component": "^2.4.3",
    "@auth/core": "^0.37.4",
    "@eventcatalog/generator-ai": "^1.1.0",
    "@eventcatalog/license": "^0.0.6",
    "@eventcatalog/linter": "^0.0.2",
    "@eventcatalog/sdk": "^2.2.7",
    "@eventcatalog/visualizer": "^0.0.5",
    "@fontsource/inter": "^5.2.5",
    "@headlessui/react": "^2.0.3",
    "@heroicons/react": "^2.1.3",
    "@huggingface/transformers": "^3.3.3",
    "@iconify-json/logos": "^1.2.4",
    "@langchain/community": "^0.3.32",
    "@langchain/openai": "^0.5.6",
    "@mlc-ai/web-llm": "^0.2.78",
    "@parcel/watcher": "^2.4.1",
    "@radix-ui/react-context-menu": "^2.2.6",
    "@radix-ui/react-dialog": "^1.1.6",
    "@radix-ui/react-dropdown-menu": "^2.1.12",
    "@radix-ui/react-tooltip": "^1.1.8",
    "@scalar/api-reference-react": "^0.4.37",
    "@tailwindcss/typography": "^0.5.13",
    "@tanstack/react-query": "^5.74.3",
    "@tanstack/react-table": "^8.17.3",
    "@xyflow/react": "^12.3.6",
    "ai": "^4.3.9",
    "astro": "^5.13.6",
    "astro-compress": "^2.3.8",
    "astro-expressive-code": "^0.40.1",
    "astro-seo": "^0.8.4",
    "auth-astro": "^4.2.0",
    "axios": "^1.7.7",
    "boxen": "^8.0.1",
    "commander": "^12.1.0",
    "concurrently": "^8.2.2",
    "cross-env": "^7.0.3",
    "dagre": "^0.8.5",
    "date-fns": "^4.1.0",
    "diff": "^7.0.0",
    "diff2html": "^3.4.48",
    "dotenv": "^16.5.0",
    "elkjs": "^0.10.0",
    "glob": "^10.4.1",
    "gray-matter": "^4.0.3",
    "html-to-image": "^1.11.11",
    "js-yaml": "^4.1.0",
    "jsonpath": "^1.1.1",
    "jsonwebtoken": "^9.0.2",
    "langchain": "^0.3.19",
    "lodash.debounce": "^4.0.8",
    "lodash.merge": "4.6.2",
    "lucide-react": "^0.453.0",
    "marked": "^15.0.6",
    "mermaid": "^11.4.1",
    "pagefind": "^1.3.0",
    "pako": "^2.1.0",
    "react": "^18.3.1",
    "react-dom": "^18.3.1",
    "react-markdown": "^10.1.0",
    "react-syntax-highlighter": "^15.6.1",
    "rehype-autolink-headings": "^7.1.0",
    "rehype-slug": "^6.0.0",
    "remark-comment": "^1.0.0",
    "remark-directive": "^3.0.0",
    "remark-gfm": "^3.0.1",
    "rimraf": "^5.0.7",
    "semver": "7.6.3",
    "shelljs": "^0.8.5",
    "tailwindcss": "^3.4.3",
    "typescript": "^5.4.5",
    "unist-util-visit": "^5.0.0",
    "update-notifier": "^7.3.1",
    "uuid": "^10.0.0"
  }
}
PACKAGE_EOF

# Replace version placeholder
sed -i.bak "s/VERSION_PLACEHOLDER/$VERSION/g" package.json
rm package.json.bak

# Copy built files from parent directory
echo "📋 Copying built files..."
cp -r ../dist ./dist
cp -r ../bin ./bin
cp -r ../eventcatalog ./eventcatalog
cp -r ../default-files-for-collections ./default-files-for-collections

# Create a simple create script
cat > create-eventcatalog.js << 'CREATE_EOF'
#!/usr/bin/env node

import { execSync } from 'node:child_process';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import fs from 'fs';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

const projectName = process.argv[2];

if (!projectName) {
  console.error('Please provide a project name');
  console.error('Usage: node create-eventcatalog.js <project-name>');
  process.exit(1);
}

const projectPath = join(process.cwd(), projectName);

if (fs.existsSync(projectPath)) {
  console.error(`Directory ${projectName} already exists`);
  process.exit(1);
}

fs.mkdirSync(projectPath, { recursive: true });

console.log(`Creating EventCatalog project: ${projectName}`);

// Copy example structure
const examplePath = join(__dirname, 'eventcatalog', 'examples', 'default');
const copyRecursive = (src, dest) => {
  const files = fs.readdirSync(src);
  
  for (const file of files) {
    const srcPath = join(src, file);
    const destPath = join(dest, file);
    
    if (fs.statSync(srcPath).isDirectory()) {
      fs.mkdirSync(destPath, { recursive: true });
      copyRecursive(srcPath, destPath);
    } else {
      fs.copyFileSync(srcPath, destPath);
    }
  }
};

copyRecursive(examplePath, projectPath);

// Create package.json for the new project
const packageJson = {
  "name": projectName,
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "node ../dist/eventcatalog.js dev",
    "build": "node ../dist/eventcatalog.js build",
    "generate": "node ../dist/eventcatalog.js generate",
    "preview": "node ../dist/eventcatalog.js preview"
  },
  "dependencies": {
    "@eventcatalog/core-production": "file:.."
  }
};

fs.writeFileSync(
  join(projectPath, 'package.json'),
  JSON.stringify(packageJson, null, 2)
);

console.log(`✅ EventCatalog project created successfully!`);
console.log(`📁 Project location: ${projectPath}`);
console.log(`\nNext steps:`);
console.log(`1. cd ${projectName}`);
console.log(`2. npm install`);
console.log(`3. npm run dev`);
CREATE_EOF

chmod +x create-eventcatalog.js

# Create README
cat > README.md << 'README_EOF'
# EventCatalog Production Package

This is a self-contained EventCatalog package for production deployment.

## Usage

1. Install dependencies:
   ```bash
   npm install
   ```

2. Create a new catalog:
   ```bash
   node create-eventcatalog.js my-catalog
   ```

3. Use the catalog:
   ```bash
   cd my-catalog
   npm install
   npm run dev
   ```

## Deployment

This package can be deployed to any environment that supports Node.js and static file serving.

### Static Deployment
```bash
cd my-catalog
npm run build
# Deploy the 'dist' directory to any static hosting service
```

### Docker Deployment
```bash
# Build Docker image
docker build -t my-eventcatalog .

# Run container
docker run -p 3000:3000 my-eventcatalog
```
README_EOF

echo "✅ Production package created: $PACKAGE_NAME"
echo "📁 Package location: $(pwd)"
echo ""
echo "🚀 Next steps:"
echo "1. cd $PACKAGE_NAME"
echo "2. npm install"
echo "3. node create-eventcatalog.js my-catalog"
