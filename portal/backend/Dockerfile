# SouverainSuite Portal Backend Dockerfile
FROM dart:3.5-sdk AS builder

WORKDIR /app

# Copy pubspec and restore dependencies
COPY pubspec.yaml .
RUN dart pub get

# Copy source files
COPY lib/ ./lib/

# Build the application
RUN dart compile exe lib/main.dart -o bin/server

# Production runtime
FROM dart:3.5-runtime

WORKDIR /app

# Copy binary from builder
COPY --from=builder /app/bin/server /app/bin/server
COPY --from=builder /app/.dart_tool /app/.dart_tool

# Install ca-certificates for HTTPS
RUN apt-get update && apt-get install -y ca-certificates && rm -rf /var/lib/apt/lists/*

# Expose port
ENV PORT=8080
EXPOSE 8080

# Start the server
CMD ["/app/bin/server"]
