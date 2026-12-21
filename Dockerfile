# Use ARG to define the node version
ARG NODE_VERSION=24

# Use the Node.js version specified by NODE_VERSION
FROM node:${NODE_VERSION}-alpine AS builder

ARG GIT_SHA
ARG BUILD_TIME

RUN apk add --no-cache git

RUN corepack enable pnpm

# Set working directory
WORKDIR /app

# Copy package.json, pnpm-lock.json and pnpm-workspace.yaml
COPY package.json ./
COPY pnpm-lock.yaml ./
COPY pnpm-workspace.yaml ./
COPY scripts ./scripts

# Install dependencies
RUN pnpm install --frozen-lockfile

# Copy the rest of the application code
COPY . .

# Build the application, then drop the dev dependencies so they don't ship in the image
RUN pnpm run build && pnpm prune --prod --ignore-scripts

FROM node:${NODE_VERSION}-alpine AS mock-warden-worker

ENV NODE_ENV=production

WORKDIR /app

COPY --from=builder /app/node_modules /app/node_modules
COPY --from=builder /app/dist /app/dist
COPY --from=builder /app/views /app/views
COPY --from=builder /app/package.json /app/package.json
COPY --from=builder /app/build-info.json /app/build-info.json

# Run as the unprivileged user of the node image. The app files stay owned by root, so the app can't change them.
USER node

# Expose the port the app runs on
EXPOSE 3000

# Start the application
CMD ["node", "dist/src/index.js"]
