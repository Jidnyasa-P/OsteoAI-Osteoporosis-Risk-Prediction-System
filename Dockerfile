# Build the existing Vite frontend without modifying its source files.
FROM node:20-alpine AS frontend-build
WORKDIR /app

COPY frontend/package*.json ./
RUN npm install

COPY frontend/ ./
ARG VITE_API_URL=https://osteoai-backend.onrender.com
ENV VITE_API_URL=${VITE_API_URL}
RUN npm run build

# Serve the production build with Nginx.
FROM nginx:1.27-alpine AS frontend-runtime
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=frontend-build /app/dist /usr/share/nginx/html
EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
