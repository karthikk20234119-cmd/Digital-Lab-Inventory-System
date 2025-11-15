FROM node:18-alpine

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
RUN npm ci --only=production

# Copy application files
COPY . .

# Create uploads directory
RUN mkdir -p uploads/reports

# Expose port
EXPOSE 5000

# Start server
CMD ["node", "src/server.js"]

