# Stage 1: Build
FROM eclipse-temurin:21-jdk-alpine AS build
WORKDIR /app

# Copy gradle files
COPY gradle gradle
COPY gradlew build.gradle.kts settings.gradle.kts gradle.properties ./

# Download dependencies
RUN ./gradlew dependencies --no-daemon

# Copy source code
COPY src src

# Build the application (fast-jar format is default in Quarkus 3.x)
RUN ./gradlew build -x test --no-daemon

# Stage 2: Runtime (UBI minimal for better container support)
FROM registry.access.redhat.com/ubi8/openjdk-21-runtime:1.20

ENV LANGUAGE='en_US:en'

# Configure JVM for containers
ENV JAVA_OPTS_APPEND="-Dquarkus.http.host=0.0.0.0 -Djava.util.logging.manager=org.jboss.logmanager.LogManager"
ENV JAVA_MAX_MEM_RATIO=75.0
ENV JAVA_INITIAL_MEM_RATIO=50.0

WORKDIR /deployments

# Copy the built artifact (fast-jar layout)
COPY --from=build --chown=185 /app/build/quarkus-app/lib/ ./lib/
COPY --from=build --chown=185 /app/build/quarkus-app/*.jar ./
COPY --from=build --chown=185 /app/build/quarkus-app/app/ ./app/
COPY --from=build --chown=185 /app/build/quarkus-app/quarkus/ ./quarkus/

EXPOSE 8080
USER 185

ENTRYPOINT ["java", "-jar", "quarkus-run.jar"]
