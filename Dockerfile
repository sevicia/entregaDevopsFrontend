# --- STAGE 1: Build ---
FROM node:20-alpine AS builder
WORKDIR /app

# Copia directa a la raíz del contenedor
COPY package*.json ./
RUN npm ci --quiet

COPY . .
RUN npm run build

# --- STAGE 2: Production ---
FROM nginx:1.25-alpine
WORKDIR /usr/share/nginx/html

RUN rm -rf ./*

# Toma los archivos directamente de /app/dist
COPY --from=builder /app/dist .

RUN chown -R nginx:nginx /usr/share/nginx/html /var/cache/nginx /var/log/nginx /etc/nginx \
    && touch /var/run/nginx.pid \
    && chown nginx:nginx /var/run/nginx.pid

USER nginx
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
