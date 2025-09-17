# EventCatalog Local Setup

This guide helps you set up EventCatalog for use within your organization without accessing external npm packages.

## Overview

EventCatalog is an open-source tool for documenting event-driven architectures. This local setup allows you to:

- Create new EventCatalog projects without using `npx @eventcatalog/create-eventcatalog`
- Use your internal package registry/artifactory
- Maintain full control over dependencies

## Quick Start

### 1. Setup EventCatalog Locally

```bash
# Run the setup script
./setup-local-eventcatalog.sh
```

This will:
- Install all dependencies using your internal registry
- Build the EventCatalog core package
- Create a local `create-eventcatalog-local` script

### 2. Create a New Catalog

```bash
# Create a new EventCatalog project
./create-eventcatalog-local my-company-catalog

# Navigate to the new project
cd my-company-catalog

# Install dependencies (using your internal registry)
npm install

# Start the development server
npm run dev
```

### 3. Access Your Catalog

Open your browser and go to: http://localhost:3000

## Project Structure

After creating a catalog, you'll have:

```
my-company-catalog/
├── domains/           # Domain documentation
├── services/          # Service documentation
├── events/            # Event documentation
├── teams/             # Team documentation
├── users/             # User documentation
├── docs/              # General documentation
├── components/        # Custom MDX components
├── public/            # Static assets
├── eventcatalog.config.js    # Main configuration
├── eventcatalog.styles.css   # Custom styles
└── package.json       # Project dependencies
```

## Available Commands

### In the EventCatalog root directory:

- `pnpm run start:catalog` - Run the example catalog
- `pnpm run build:bin` - Build the core package
- `./create-eventcatalog-local <name>` - Create new catalog

### In your catalog project:

- `npm run dev` - Start development server
- `npm run build` - Build static site
- `npm run generate` - Run generators
- `npm run preview` - Preview built site

## Configuration

### EventCatalog Configuration

Edit `eventcatalog.config.js` to customize your catalog:

```javascript
export default {
  title: 'My Company Event Catalog',
  tagline: 'Discover, Explore and Document your Event Driven Architectures',
  organizationName: 'My Company',
  homepageLink: 'https://mycompany.com',
  // ... more configuration options
};
```

### Package Registry Configuration

To use your internal package registry, create/update `.npmrc`:

```
registry=https://your-internal-registry.com/
@eventcatalog:registry=https://your-internal-registry.com/
```

## Deployment Options

### Static Site Generation

```bash
# Build the static site
npm run build

# The built files will be in the 'dist' directory
# Deploy the 'dist' directory to any static hosting service
```

### Docker Deployment

```bash
# Build Docker image
docker build -f Dockerfile -t my-eventcatalog .

# Run container
docker run -p 3000:3000 my-eventcatalog
```

## Customization

### Adding Custom Components

Create custom MDX components in the `components/` directory:

```jsx
// components/MyCustomComponent.jsx
export default function MyCustomComponent({ title, content }) {
  return (
    <div className="my-custom-component">
      <h3>{title}</h3>
      <p>{content}</p>
    </div>
  );
}
```

### Custom Styling

Add custom CSS in `eventcatalog.styles.css`:

```css
/* Custom styles for your catalog */
.my-custom-component {
  background: #f0f0f0;
  padding: 1rem;
  border-radius: 4px;
}
```

## Troubleshooting

### Common Issues

1. **Port already in use**: Change the port in your package.json scripts
2. **Build failures**: Ensure all dependencies are installed from your internal registry
3. **Permission errors**: Make sure scripts are executable (`chmod +x`)

### Getting Help

- Check the [EventCatalog Documentation](https://www.eventcatalog.dev)
- Review the example catalog in the `examples/default` directory
- Check the generated logs for specific error messages

## Advanced Usage

### Using Generators

EventCatalog supports generators to automatically create documentation from various sources:

```javascript
// eventcatalog.config.js
export default {
  // ... other config
  generators: [
    [
      '@eventcatalog/generator-asyncapi',
      {
        services: [{
          path: './asyncapi-files/asyncapi.yaml',
          id: 'my-service',
          name: 'My Service',
          version: '1.0.0'
        }]
      }
    ]
  ]
};
```

### Custom Themes

You can customize the appearance by modifying the Astro configuration and CSS files in the `eventcatalog/` directory.

## Security Considerations

- Keep your internal package registry secure
- Regularly update dependencies
- Review generated content before deployment
- Use environment variables for sensitive configuration

## Support

For issues specific to this local setup, check the generated logs and ensure all dependencies are properly installed from your internal registry.
