# Project Changelog

## Session: 2026-01-20

### Initial Project Setup (JJ commit: `uopwlsml`)

**Created Quarkus REST Client project with Maven:**
- Created Maven project structure (`src/main/java`, `src/main/resources`, `src/test/java`)
- Created `pom.xml` with Quarkus 3.17.0 dependencies:
  - `quarkus-rest` and `quarkus-rest-jackson`
  - `quarkus-rest-client` and `quarkus-rest-client-jackson`
  - `quarkus-arc`
  - `quarkus-junit5` and `rest-assured` for testing

**Created Java source files:**
- `src/main/java/org/example/Post.java` - DTO model for posts
- `src/main/java/org/example/PostClient.java` - REST client interface using MicroProfile REST Client
- `src/main/java/org/example/PostResource.java` - JAX-RS resource exposing `/api/posts` endpoints
- `src/test/java/org/example/PostResourceTest.java` - Basic integration tests

**Created configuration:**
- `src/main/resources/application.properties` - REST client config pointing to JSONPlaceholder API

**Initialized JJ (Jujutsu) version control:**
- Ran `jj git init --colocate` for Git compatibility
- Created `.gitignore` for Maven/IDE/OS files

**Created VS Code devcontainer:**
- `.devcontainer/devcontainer.json` - Java 21, Maven, Quarkus extensions
- `.devcontainer/Dockerfile` - Ubuntu base with JJ v0.27.0

---

### Convert to Gradle and YAML (JJ commit: `kqvlyyls`)

**Converted from Maven to Gradle:**
- Deleted `pom.xml`
- Created `build.gradle.kts` with Kotlin DSL
- Created `settings.gradle.kts` with plugin management
- Created `gradle.properties` with Quarkus version properties
- Created `gradle/wrapper/gradle-wrapper.properties` (Gradle 8.11)

**Converted configuration to YAML:**
- Deleted `src/main/resources/application.properties`
- Created `src/main/resources/application.yaml`
- Added `quarkus-config-yaml` dependency

**Updated devcontainer:**
- Changed from Maven to Gradle (`installMaven: false`, `installGradle: true`)
- Replaced `vscjava.vscode-maven` with `vscjava.vscode-gradle`
- Updated `postCreateCommand` to generate Gradle wrapper and resolve dependencies

**Updated `.gitignore`:**
- Replaced Maven ignores with Gradle ignores (`build/`, `.gradle/`)
- Added `target/` for legacy Maven builds

---

### Started Quarkus Dev Mode

**Generated Gradle wrapper in devcontainer:**
- Created minimal `gradlew` script
- Downloaded `gradle-wrapper.jar` for Gradle 8.11
- Devcontainer had Gradle 9.3 (incompatible with Quarkus), wrapper uses 8.11

**Started application:**
- Ran `./gradlew quarkusDev -Dquarkus.http.host=0.0.0.0` in devcontainer
- Quarkus started in 2.5s on port 8080
- Verified REST endpoint working: `GET /api/posts/1` returns JSON from JSONPlaceholder API

---

### Added OpenAPI Specification

**Added SmallRye OpenAPI extension:**
- Added `quarkus-smallrye-openapi` dependency to `build.gradle.kts`
- Enables automatic OpenAPI 3.1.0 spec generation
- Includes Swagger UI at `/q/swagger-ui`

**Added OpenAPI annotations to Post.java:**
- `@Schema` annotations with descriptions and examples for all fields

**Added OpenAPI annotations to PostResource.java:**
- `@Tag` for API grouping ("Posts")
- `@Operation` with summary and description for each endpoint
- `@APIResponse` with response codes and content types
- `@Parameter` for path parameters

**Updated application.yaml:**
- Added `smallrye-openapi` config with API title, version, and description

**Available endpoints:**
- `GET /q/openapi` - OpenAPI spec (YAML)
- `GET /q/openapi?format=json` - OpenAPI spec (JSON)
- `GET /q/swagger-ui` - Swagger UI (browser)

**Saved spec to file:**
- `openapi.yaml` - Static copy of the OpenAPI spec

**Added port forwarding to devcontainer:**
- Added `forwardPorts: [8080]` to `devcontainer.json`
- Enables access to `http://localhost:8080` from host after rebuild

---

### Added Kubernetes Deployment (JJ commit: `ykntnlsk`)

**Created production Dockerfile:**
- Multi-stage build with eclipse-temurin:21
- Stage 1: Build with JDK Alpine
- Stage 2: Runtime with JRE Alpine
- Non-root user for security
- Exposes port 8080

**Created Kubernetes manifests (`k8s/`):**
- `deployment.yaml` - Deployment with resource limits, health probes
- `service.yaml` - ClusterIP Service exposing port 80 → 8080
- `kustomization.yaml` - Kustomize configuration

**Added health extension:**
- Added `quarkus-smallrye-health` for Kubernetes liveness/readiness probes
- Endpoints: `/q/health/live`, `/q/health/ready`

**Build and deploy commands:**
```bash
# Build container image
docker build -t quarkus-rest-client:latest .

# Deploy to Kubernetes
kubectl apply -k k8s/
```

---

### Added Ingress and KRO Support

**Added Ingress resource (`k8s/ingress.yaml`):**
- NGINX Ingress with host-based routing
- Default host: `quarkus-rest-client.local`
- Updated `kustomization.yaml` to include ingress

**Created KRO ResourceGraphDefinition (`kro/`):**
- `resourcegraphdefinition.yaml` - Defines `QuarkusApplication` custom resource
- `example-instance.yaml` - Example usage with custom images

**KRO QuarkusApplication spec parameters:**
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `image` | string | `quarkus-rest-client:latest` | Container image name |
| `imageRegistry` | string | `""` | Optional registry prefix |
| `imagePullPolicy` | string | `IfNotPresent` | Pull policy |
| `replicas` | integer | `1` | Number of replicas |
| `host` | string | `quarkus-rest-client.local` | Ingress hostname |
| `resources` | object | 256Mi/512Mi | CPU/memory limits |

**Deploy with KRO:**
```bash
# Install KRO ResourceGraphDefinition
kubectl apply -f kro/resourcegraphdefinition.yaml

# Create an instance
kubectl apply -f kro/example-instance.yaml
```

---

### Added Native Build and Container Optimization

**Created Dockerfile.native:**
- Multi-stage build with GraalVM native-image
- Uses `quay.io/quarkus/quarkus-micro-image:2.0` (minimal ~10MB base)
- Native executable with ~50ms startup time
- Final image size ~100MB (vs ~300MB JVM)

**Updated JVM Dockerfile:**
- Uses Red Hat UBI8 OpenJDK 21 runtime (production-ready)
- Container-aware JVM memory settings (`JAVA_MAX_MEM_RATIO`)
- Proper non-root user (UID 185)
- Fast-jar packaging format

**Added container-image-docker extension:**
- Enables `./gradlew build -Dquarkus.container-image.build=true`
- Auto-generates optimized container images

**Updated application.yaml:**
- Container image configuration (name, tag, registry)
- Native build resource includes
- Fast-jar package type

**Build commands:**
```bash
# JVM build (container-optimized)
docker build -t quarkus-rest-client:jvm .

# Native build (GraalVM)
docker build -f Dockerfile.native -t quarkus-rest-client:native .

# Or using Quarkus extension
./gradlew build -Dquarkus.container-image.build=true
./gradlew build -Dquarkus.native.enabled=true -Dquarkus.container-image.build=true
```

**Comparison:**
| Metric | JVM | Native |
|--------|-----|--------|
| Startup time | ~1.5s | ~50ms |
| Memory (RSS) | ~150MB | ~30MB |
| Image size | ~300MB | ~100MB |
| Build time | ~30s | ~3-5min |

---

### Added Makefile

**Created Makefile with targets:**
- `make build` / `make build-jvm` - Build JVM container image
- `make build-native` - Build native container image
- `make build-all` - Build both images
- `make run` / `make run-jvm` - Run JVM container locally
- `make run-native` - Run native container locally
- `make stop` - Stop running container
- `make push` - Push image to registry
- `make deploy` - Deploy to Kubernetes
- `make undeploy` - Remove from Kubernetes
- `make dev` - Run Quarkus dev mode
- `make test` - Run tests
- `make help` - Show all targets

**Variables:**
- `IMAGE_NAME` - Container image name (default: `quarkus-rest-client`)
- `IMAGE_TAG` - Image tag (default: `latest`)
- `REGISTRY` - Container registry (optional)
- `NAMESPACE` - Kubernetes namespace (default: `default`)

**Usage:**
```bash
make build                    # Build JVM image
make build-native             # Build native image
make run                      # Run locally
REGISTRY=ghcr.io/myorg make push  # Push to registry
```

---

### Added Daemonless Container Builds

**Updated devcontainer with container tools:**
- Added Podman (daemonless container tool)
- Added kubectl and Helm for Kubernetes
- No Docker daemon required inside devcontainer

**Updated Makefile for daemonless builds:**
- Auto-detects podman or docker (`CONTAINER_TOOL` variable)
- All build/run/push commands work with either tool
- Added `make check-tools` to verify installed tools
- Added `make info` to show container tool in use

**Usage in devcontainer:**
```bash
make check-tools              # Verify tools are available
make build                    # Build with podman (daemonless)
CONTAINER_TOOL=docker make build  # Force docker if preferred
```

---

## Project Structure

```
quarkus-rest-client/
├── .devcontainer/
│   ├── devcontainer.json
│   └── Dockerfile
├── gradle/
│   └── wrapper/
│       └── gradle-wrapper.properties
├── k8s/
│   ├── deployment.yaml
│   ├── ingress.yaml
│   ├── kustomization.yaml
│   └── service.yaml
├── kro/
│   ├── example-instance.yaml
│   └── resourcegraphdefinition.yaml
├── src/
│   ├── main/
│   │   ├── java/org/example/
│   │   │   ├── Post.java
│   │   │   ├── PostClient.java
│   │   │   └── PostResource.java
│   │   └── resources/
│   │       └── application.yaml
│   └── test/
│       └── java/org/example/
│           └── PostResourceTest.java
├── .gitignore
├── build.gradle.kts
├── CHANGELOG.md
├── Dockerfile
├── Dockerfile.native
├── gradle.properties
├── Makefile
├── openapi.yaml
└── settings.gradle.kts
```

## How to Run

1. Open in VS Code and reopen in devcontainer
2. The container will generate the Gradle wrapper and download dependencies
3. Run: `./gradlew quarkusDev`
4. Access endpoints:
   - `http://localhost:8080/api/posts` - REST API
   - `http://localhost:8080/q/openapi` - OpenAPI spec
   - `http://localhost:8080/q/swagger-ui` - Swagger UI
