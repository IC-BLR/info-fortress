# syntax=docker/dockerfile:1
FROM node:20-alpine AS build

WORKDIR /src

# Install dependencies first for layer caching
COPY package.json package-lock.json ./
RUN --mount=type=secret,id=zscaler_ca,required=false \
    if [ -s /run/secrets/zscaler_ca ]; then \
      export NODE_EXTRA_CA_CERTS=/run/secrets/zscaler_ca; \
    fi && \
    npm install --no-audit --no-fund --legacy-peer-deps && \
    npm install --no-save --no-audit --no-fund --legacy-peer-deps react-is

# Copy application source and build static bundle
COPY . .
RUN npm run build

FROM nginx:alpine

COPY --from=build /src/build /usr/share/nginx/html

EXPOSE 80

