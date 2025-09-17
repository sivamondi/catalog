#!/usr/bin/env node

import { execSync } from 'node:child_process';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import fs from 'fs';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

// Get the project name from command line arguments
const projectName = process.argv[2];

if (!projectName) {
  console.error('Please provide a project name');
  console.error('Usage: node create-local-eventcatalog.js <project-name>');
  process.exit(1);
}

const projectPath = join(process.cwd(), projectName);

// Create project directory
if (fs.existsSync(projectPath)) {
  console.error(`Directory ${projectName} already exists`);
  process.exit(1);
}

fs.mkdirSync(projectPath, { recursive: true });

console.log(`Creating EventCatalog project: ${projectName}`);

// Copy the example catalog structure
const examplePath = join(__dirname, 'examples', 'default');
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

// Create a package.json for the new project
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
    "@eventcatalog/core": "file:.."
  }
};

fs.writeFileSync(
  join(projectPath, 'package.json'),
  JSON.stringify(packageJson, null, 2)
);

// Create a .gitignore file
const gitignore = `# Dependencies
node_modules/
.eventcatalog-core/

# Build outputs
dist/
public/pagefind/

# Environment variables
.env
.env.local
.env.production

# OS generated files
.DS_Store
.DS_Store?
._*
.Spotlight-V100
.Trashes
ehthumbs.db
Thumbs.db
`;

fs.writeFileSync(join(projectPath, '.gitignore'), gitignore);

// Create a README.md
const readme = `# ${projectName}

This is an EventCatalog project created locally.

## Getting Started

1. Install dependencies:
   \`\`\`bash
   npm install
   \`\`\`

2. Start the development server:
   \`\`\`bash
   npm run dev
   \`\`\`

3. Build the catalog:
   \`\`\`bash
   npm run build
   \`\`\`

## Project Structure

- \`domains/\` - Domain documentation
- \`services/\` - Service documentation  
- \`events/\` - Event documentation
- \`teams/\` - Team documentation
- \`users/\` - User documentation
- \`eventcatalog.config.js\` - EventCatalog configuration
- \`eventcatalog.styles.css\` - Custom styles

## Documentation

Visit [EventCatalog Documentation](https://www.eventcatalog.dev) for more information.
`;

fs.writeFileSync(join(projectPath, 'README.md'), readme);

console.log(`✅ EventCatalog project created successfully!`);
console.log(`📁 Project location: ${projectPath}`);
console.log(`\nNext steps:`);
console.log(`1. cd ${projectName}`);
console.log(`2. npm install`);
console.log(`3. npm run dev`);
console.log(`\nVisit http://localhost:3000 to view your catalog`);
