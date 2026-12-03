# Stage 1: Build React/Vite application
FROM node:22-alpine AS build

WORKDIR /app

COPY package*.json ./

RUN npm ci

COPY . .

RUN npm run build


# Stage 2: Serve application with NGINX
FROM nginx:alpine

COPY --from=build /app/dist /usr/share/nginx/html

ARG BUILD_SHA=development
RUN printf "%s\n" "$BUILD_SHA" > /usr/share/nginx/html/version.txt

COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
