# Etapa 1: build de la aplicación React
FROM node:20-alpine AS builder
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci --ignore-scripts

COPY . .
ARG VITE_API_BASE_URL=
ARG VITE_VENTAS_API_URL=
ARG VITE_DESPACHOS_API_URL=
ENV VITE_API_BASE_URL=${VITE_API_BASE_URL}
ENV VITE_VENTAS_API_URL=${VITE_VENTAS_API_URL}
ENV VITE_DESPACHOS_API_URL=${VITE_DESPACHOS_API_URL}
RUN npm run build

# Etapa 2: servidor nginx (usuario no root)
FROM nginx:1.27-alpine AS runtime

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/dist /usr/share/nginx/html

RUN chown -R nginx:nginx /usr/share/nginx/html \
    /var/cache/nginx \
    /var/log/nginx \
    /etc/nginx/conf.d \
    && touch /var/run/nginx.pid \
    && chown nginx:nginx /var/run/nginx.pid

USER nginx
EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]
