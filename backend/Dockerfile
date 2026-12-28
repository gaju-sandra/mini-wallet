# A small Linux system with Node 24 already installed
FROM node:24-alpine

WORKDIR /app

# Install the packages first, so Docker can reuse this step
COPY package*.json ./
RUN npm ci --omit=dev

# Copy the code and the CSV files
COPY . .

# Run as a normal user, not as the administrator
USER node

EXPOSE 4000
CMD ["node", "src/server.ts"]