FROM ghcr.io/cirruslabs/flutter:3.41.2 AS builder
WORKDIR /app
ARG API_BASE_URL=http://localhost:3001/api/v1
ARG KEYCLOAK_ISSUER_URL=http://localhost:8080/realms/kost-management
ARG KEYCLOAK_CLIENT_ID=kost-web
ARG APP_REDIRECT_URI=http://localhost:8081/auth/callback
ARG APP_LOGOUT_REDIRECT_URI=http://localhost:8081/login

COPY pubspec.* ./
RUN flutter pub get
COPY . .
RUN flutter build web --release --no-web-resources-cdn \
  --dart-define=API_BASE_URL=${API_BASE_URL} \
  --dart-define=KEYCLOAK_ISSUER_URL=${KEYCLOAK_ISSUER_URL} \
  --dart-define=KEYCLOAK_CLIENT_ID=${KEYCLOAK_CLIENT_ID} \
  --dart-define=APP_REDIRECT_URI=${APP_REDIRECT_URI} \
  --dart-define=APP_LOGOUT_REDIRECT_URI=${APP_LOGOUT_REDIRECT_URI}

FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/build/web /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
