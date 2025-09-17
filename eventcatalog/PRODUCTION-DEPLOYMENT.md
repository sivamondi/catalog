# EventCatalog Production Deployment Guide

This guide covers different approaches for deploying EventCatalog in production environments.

## 🎯 Deployment Options Overview

| Approach | Best For | Complexity | Dependencies |
|----------|----------|------------|--------------|
| **Static Site** | Simple hosting, CDN | Low | None |
| **Docker Container** | Containerized environments | Medium | Docker |
| **Self-Contained Package** | Internal distribution | Medium | Node.js |
| **Server-Side Rendering** | Dynamic content | High | Node.js server |

## 🚀 Option 1: Static Site Generation (Recommended)

### What it does:
- Builds a completely static website
- No server-side dependencies
- Can be hosted on any static hosting service

### How to use:

```bash
# 1. Create a catalog project
./create-local-eventcatalog.js my-production-catalog

# 2. Build static site
./deploy-static.sh my-production-catalog

# 3. Deploy the 'dist' folder to your hosting service
```

### Hosting Options:
- **AWS S3 + CloudFront**
- **Netlify**
- **Vercel**
- **GitHub Pages**
- **Azure Static Web Apps**
- **Google Cloud Storage**

### Example AWS S3 Deployment:
```bash
# Upload to S3
aws s3 sync my-production-catalog/dist/ s3://your-bucket-name --delete

# Set up CloudFront distribution for custom domain
```

## 🐳 Option 2: Docker Container Deployment

### What it does:
- Creates a containerized version
- Includes nginx for serving static files
- Easy to deploy in containerized environments

### How to use:

```bash
# 1. Build Docker image
docker build -f Dockerfile.production -t my-eventcatalog .

# 2. Run container
docker run -p 80:80 my-eventcatalog

# 3. Access at http://localhost
```

### Docker Compose Example:
```yaml
version: '3.8'
services:
  eventcatalog:
    build:
      context: .
      dockerfile: Dockerfile.production
    ports:
      - "80:80"
    environment:
      - NODE_ENV=production
    restart: unless-stopped
```

### Kubernetes Deployment:
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: eventcatalog
spec:
  replicas: 3
  selector:
    matchLabels:
      app: eventcatalog
  template:
    metadata:
      labels:
        app: eventcatalog
    spec:
      containers:
      - name: eventcatalog
        image: my-eventcatalog:latest
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: eventcatalog-service
spec:
  selector:
    app: eventcatalog
  ports:
  - port: 80
    targetPort: 80
  type: LoadBalancer
```

## 📦 Option 3: Self-Contained Package

### What it does:
- Creates a standalone package with all dependencies
- Can be distributed internally
- No need for source code access

### How to use:

```bash
# 1. Create production package
./create-production-package.sh eventcatalog-prod

# 2. Distribute the package
cd eventcatalog-prod
npm pack  # Creates .tgz file

# 3. Install in target environment
npm install eventcatalog-prod-2.56.2.tgz

# 4. Create and use catalogs
node create-eventcatalog.js my-catalog
cd my-catalog
npm install
npm run dev
```

## ⚙️ Option 4: Server-Side Rendering (Advanced)

### What it does:
- Renders pages on the server
- Supports dynamic content
- Requires Node.js server

### Configuration:
```javascript
// eventcatalog.config.js
export default {
  // ... other config
  output: 'server',  // Enable SSR
  adapter: '@astrojs/node',
  // ... rest of config
};
```

### Deployment:
```bash
# Build for server deployment
npm run build

# Start server
npm run start
```

## 🔧 Production Configuration

### Environment Variables:
```bash
# .env.production
NODE_ENV=production
EVENTCATALOG_BASE_URL=https://your-domain.com
EVENTCATALOG_ANALYTICS=true
```

### Performance Optimization:
```javascript
// eventcatalog.config.js
export default {
  // ... other config
  compress: true,  // Enable compression
  build: {
    inlineStylesheets: 'auto',  // Inline critical CSS
  },
  // ... rest of config
};
```

### Security Headers:
```javascript
// middleware.ts
export function onRequest(context, next) {
  context.response.headers.set('X-Frame-Options', 'SAMEORIGIN');
  context.response.headers.set('X-Content-Type-Options', 'nosniff');
  context.response.headers.set('X-XSS-Protection', '1; mode=block');
  return next();
}
```

## 📊 Monitoring and Analytics

### Built-in Analytics:
```javascript
// eventcatalog.config.js
export default {
  // ... other config
  analytics: {
    googleAnalytics: 'GA_MEASUREMENT_ID',
    // or
    plausible: {
      domain: 'your-domain.com'
    }
  }
};
```

### Custom Monitoring:
```javascript
// Add to your catalog
export default {
  // ... other config
  integrations: [
    // Add custom monitoring
  ]
};
```

## 🚨 Troubleshooting

### Common Issues:

1. **Build Failures**:
   ```bash
   # Check Node.js version
   node --version  # Should be 18+
   
   # Clear cache and rebuild
   rm -rf node_modules package-lock.json
   npm install
   npm run build
   ```

2. **Static Site Not Loading**:
   - Check if `dist` directory exists
   - Verify all files are uploaded
   - Check for 404 errors in browser console

3. **Docker Container Issues**:
   ```bash
   # Check container logs
   docker logs <container-id>
   
   # Check if port is accessible
   docker port <container-id>
   ```

4. **Performance Issues**:
   - Enable gzip compression
   - Use CDN for static assets
   - Optimize images
   - Check bundle size

## 🔄 CI/CD Integration

### GitHub Actions Example:
```yaml
name: Deploy EventCatalog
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
        node-version: '20'
        
    - name: Install dependencies
      run: npm install
      
    - name: Build EventCatalog
      run: npm run build:bin
      
    - name: Build static site
      run: ./deploy-static.sh my-catalog
      
    - name: Deploy to S3
      run: aws s3 sync my-catalog/dist/ s3://${{ secrets.S3_BUCKET }} --delete
```

## 📈 Scaling Considerations

### For High Traffic:
- Use CDN (CloudFront, Cloudflare)
- Implement caching strategies
- Consider edge computing
- Monitor performance metrics

### For Multiple Teams:
- Use self-contained packages
- Implement proper access controls
- Set up automated deployment
- Monitor usage patterns

## 🎯 Recommended Production Setup

For most organizations, I recommend:

1. **Development**: Use the `"file:.."` approach for local development
2. **Staging**: Use static site generation for testing
3. **Production**: Use Docker containers with static site generation
4. **Distribution**: Use self-contained packages for internal teams

This gives you the best balance of flexibility, performance, and maintainability.
