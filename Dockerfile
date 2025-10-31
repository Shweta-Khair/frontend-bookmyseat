# Stage 1: Build
#modified as per best practices
FROM node:20-alpine AS build
WORKDIR /app
# Only copy package.json and package-lock.json for npm install
COPY package.json package-lock.json ./
RUN npm ci
# Copy only source and config files needed for build
COPY angular.json ./
COPY src ./src
COPY public ./public
COPY tailwind.config.js ./
COPY postcss.config.js ./
COPY tsconfig.json ./
COPY tsconfig.app.json ./
COPY tsconfig.spec.json ./
RUN npm run build -- --configuration=production

# Stage 2: Serve with Nginx
FROM nginx:1.25.3-alpine
COPY --from=build /app/dist/frontend-service/browser /usr/share/nginx/html
COPY nginx.conf /etc/nginx/nginx.conf
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 CMD wget --spider -q http://localhost:80/ || exit 1
CMD ["nginx", "-g", "daemon off;"]
