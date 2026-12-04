# Template: static UI (build → nginx)

```dockerfile
# syntax=docker/dockerfile:1
FROM node:20-alpine AS build
WORKDIR /src
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM nginx:alpine
COPY --from=build /src/dist /usr/share/nginx/html
EXPOSE 80
```

Use multi-stage so Node tooling is not in the runtime image. Pin `nginx` and `node` digests when practical.