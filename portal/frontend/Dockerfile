# SouverainSuite Portal Frontend Dockerfile

# Stage 1: Build Flutter app
FROM dart:3.5-sdk AS builder

WORKDIR /app

# Install Flutter
RUN git clone https://github.com/flutter/flutter.git --depth 1 -b stable /flutter
ENV PATH="/flutter/bin:$PATH"

# Run flutter doctor
RUN flutter doctor

# Copy pubspec and restore dependencies
COPY pubspec.yaml .
RUN flutter pub get

# Copy source files
COPY lib/ ./lib/

# Create assets directory (required)
RUN mkdir -p assets/images assets/icons
RUN touch assets/images/.gitkeep assets/icons/.gitkeep

# Build Flutter web
RUN flutter build web --release

# Stage 2: Nginx for serving
FROM nginx:alpine

# Copy built Flutter app
COPY --from=builder /app/build/web /usr/share/nginx/html

# Copy custom nginx config
COPY nginx.conf /etc/nginx/nginx.conf

# Expose port
EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
