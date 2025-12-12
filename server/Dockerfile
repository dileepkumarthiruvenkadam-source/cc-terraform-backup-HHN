# Use an official Node.js runtime as a parent image
FROM node:16-alpine

# Install nc for health checks
RUN apk add --no-cache netcat-openbsd

# Set the working directory
WORKDIR /app

# Copy package.json and install dependencies
COPY package.json .
RUN npm install

# Copy the rest of the application files
COPY . .

# Expose the port Cloud Run will use
EXPOSE 8080

# Start the Node.js server
CMD ["node", "server.js"]
