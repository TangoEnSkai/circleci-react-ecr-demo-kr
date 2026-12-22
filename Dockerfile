FROM node:22-alpine AS build-deps

WORKDIR /usr/src/app

# Copy only dependency manifests first to leverage Docker layer caching.
# npm ci re-runs only when package.json or package-lock.json changes.
COPY frontend/package.json frontend/package-lock.json ./frontend/

WORKDIR /usr/src/app/frontend

RUN npm ci

# Copy the rest of the source after dependencies are installed
WORKDIR /usr/src/app
COPY . ./

RUN cd frontend && npm run build

# The stock nginx image cannot start as a non-root user: its pid file and cache
# directories belong to root. This variant runs as nginx and listens on 8080.
FROM nginxinc/nginx-unprivileged:1.27-alpine
COPY --from=build-deps /usr/src/app/frontend/build /usr/share/nginx/html
EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]
