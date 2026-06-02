# --- STAGE 1: Build (Compilación de la aplicación) ---
# Usamos una imagen de Node basada en Alpine por rendimiento y ligereza
FROM node:20-alpine AS builder
WORKDIR /app

# 1. Copiar los archivos de definición de dependencias
COPY package*.json ./

# Instalar dependencias omitiendo cachés innecesarias
RUN npm ci --quiet

# 2. Copiar el resto del código fuente del frontend
COPY . .

# Compilar la aplicación. Vite generará los archivos estáticos en la carpeta /app/dist
RUN npm run build

# --- STAGE 2: Production (Servidor web de producción) ---
# Usamos Nginx Alpine para servir los archivos estáticos de forma ultra eficiente
FROM nginx:1.25-alpine
WORKDIR /usr/share/nginx/html

# Eliminar los archivos por defecto que trae la imagen de Nginx
RUN rm -rf ./*

# Copiar UNICAMENTE los archivos compilados en el Stage 1 (carpeta dist)
COPY --from=builder /app/dist .

# --- CONFIGURACIÓN DE SEGURIDAD (Mínimo Privilegio / No-Root) ---
# Modificar los permisos de las carpetas de Nginx para que el usuario 'nginx' (no-root)
# pueda gestionarlos sin requerir privilegios de administrador (Satisface la pauta IE1)
RUN chown -R nginx:nginx /usr/share/nginx/html /var/cache/nginx /var/log/nginx /etc/nginx \
    && touch /var/run/nginx.pid \
    && chown nginx:nginx /var/run/nginx.pid

# Cambiar el contexto de ejecución al usuario sin privilegios 'nginx'
USER nginx

# El puerto estándar donde escuchará nuestro contenedor web
EXPOSE 80

# Iniciar Nginx en primer plano para que Docker controle correctamente el ciclo de vida
CMD ["nginx", "-g", "daemon off;"]
