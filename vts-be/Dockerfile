# =============================================================================
# VTS Backend - Production Optimized Dockerfile
# =============================================================================
# Multi-stage build để tối ưu kích thước image
# Stage 1: Build application với Maven
# Stage 2: Runtime với JRE only
# =============================================================================

# =============================================================================
# STAGE 1: BUILD
# =============================================================================
FROM maven:3.9-eclipse-temurin-17-alpine AS builder

# Metadata
LABEL stage=builder
LABEL maintainer="VTS Team"

# Set working directory
WORKDIR /app

# Copy pom.xml trước để tận dụng Docker layer caching
# Chỉ re-download dependencies khi pom.xml thay đổi
COPY pom.xml .

# Download dependencies (cached nếu pom.xml không đổi)
RUN mvn dependency:go-offline -B

# Copy source code
COPY src ./src

# Build application (skip tests for faster build, run tests in CI)
RUN mvn clean package -DskipTests -B

# Verify JAR file was created
RUN ls -lh target/ && \
    test -f target/VTS-0.0.1-SNAPSHOT.jar || (echo "JAR file not found!" && exit 1)

# =============================================================================
# STAGE 2: RUNTIME
# =============================================================================
FROM eclipse-temurin:17-jre-alpine

# Metadata
LABEL maintainer="VTS Team"
LABEL description="VTS Backend Production Image"
LABEL version="1.0.0"

# Create non-root user for security best practices
RUN addgroup -S vtsgroup && adduser -S vtsuser -G vtsgroup

# Set working directory
WORKDIR /app

# Install utilities (optional, for debugging)
RUN apk add --no-cache curl tzdata && \
    cp /usr/share/zoneinfo/Asia/Ho_Chi_Minh /etc/localtime && \
    echo "Asia/Ho_Chi_Minh" > /etc/timezone && \
    apk del tzdata

# Copy JAR from builder stage
COPY --from=builder /app/target/VTS-0.0.1-SNAPSHOT.jar ./app.jar

# Copy application config (base config, secrets via env vars)
COPY --from=builder /app/src/main/resources/application.yaml ./config/
COPY --from=builder /app/src/main/resources/application-prod.yaml ./config/

# Change ownership to non-root user
RUN chown -R vtsuser:vtsgroup /app

# Switch to non-root user
USER vtsuser

# Expose port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:8080/actuator/health || exit 1

# JVM options for production
ENV JAVA_OPTS="-Xms512m -Xmx1024m -XX:+UseG1GC -XX:MaxGCPauseMillis=200 -XX:+UseStringDeduplication"

# Run application with production profile
# Environment variables will be injected from Docker Compose or runtime
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar --spring.profiles.active=prod --spring.config.additional-location=file:./config/"]
