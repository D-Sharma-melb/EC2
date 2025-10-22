# --- Base Build Stage ---
FROM node:20-alpine AS builder

# Install required packages
RUN apk add --no-cache libc6-compat python3 make g++

WORKDIR /app

# Copy package files first (for caching)
COPY package*.json ./

# Install all dependencies (including dev)
RUN npm install

# Copy the rest of the app
COPY . .

# Generate Prisma client
RUN npx prisma generate

# Build the Next.js app
RUN npm run build


# --- Production Stage ---
FROM node:20-alpine AS runner

WORKDIR /app

# Only copy needed files from builder
COPY --from=builder /app/package*.json ./
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public
COPY --from=builder /app/prisma ./prisma
COPY --from=builder /app/logs ./logs

# Set NODE_ENV to production
ENV NODE_ENV=production

# Expose the app port
EXPOSE 3000

# Start the app
CMD ["npm", "run", "start"]
