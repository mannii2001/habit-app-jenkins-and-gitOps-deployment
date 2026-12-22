
# Stage 1: BUILD STAGE

FROM maven:3.9.12-eclipse-temurin-21 AS build

WORKDIR /app

# Copy Maven configuration
COPY pom.xml .

# Download dependencies for better build caching
RUN mvn -B dependency:go-offline

# Copy application source code
COPY src ./src

# Build and package the application
# Runs tests and generates the executable Spring Boot JAR
RUN mvn -B clean package -DskipTests=false


# Stage 2: PRODUCTION RUNTIME STAGE

FROM eclipse-temurin:21-jre-jammy AS production

WORKDIR /app

RUN groupadd --system appgroup && \
    useradd --system \
            --gid appgroup \
            --home-dir /app \
            --shell /usr/sbin/nologin \
            appuser

COPY --from=build --chown=appuser:appgroup \
    /app/target/habit-tracker.jar \
    /app/habit-tracker.jar

# Switch to non-root user
USER appuser

# Spring Boot default application port
EXPOSE 8080

# JVM memory optimization for containers
ENV JAVA_OPTS="-XX:MaxRAMPercentage=75.0"

ENTRYPOINT ["sh", "-c", "exec java $JAVA_OPTS -jar /app/habit-tracker.jar"]
