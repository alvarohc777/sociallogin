# Stage 1: dependencies (also the dev server of docker-compose-dev.yml)
FROM node:22-slim AS develop
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .

# Stage 2: build the SPA
FROM develop AS build
RUN npx quasar build

# Stage 3: nginx with the built files. It also forwards the backend paths.
FROM nginx:1.28-alpine AS production-stage
# In a Web App with sidecars, all containers share localhost.
ENV BACKEND_UPSTREAM=http://127.0.0.1:8000
COPY --from=build /app/dist/spa/ /usr/share/nginx/html
COPY nginx/templates/ /etc/nginx/templates/
EXPOSE 80
