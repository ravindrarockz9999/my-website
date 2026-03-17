FROM alpine:3.19 AS builder
WORKDIR /app
COPY index.html ./
# Add any extra static assets here (css/, js/, images/)

# ─────────────────────────────────────────────
#  Stage 2 – Serve with nginx
# ─────────────────────────────────────────────
FROM nginx:1.25-alpine

# Remove default nginx page
RUN rm -rf /usr/share/nginx/html/*

# Copy static files
COPY --from=builder /app/ /usr/share/nginx/html/

# Copy custom nginx config
COPY nginx/nginx.conf /etc/nginx/conf.d/default.conf

# Cloud Run passes PORT env var (default 8080)
ENV PORT=8080
EXPOSE 8080

# Replace the port in nginx config at runtime
CMD ["/bin/sh", "-c", \
  "sed -i 's/NGINX_PORT/'$PORT'/g' /etc/nginx/conf.d/default.conf && \
   nginx -g 'daemon off;'"]
