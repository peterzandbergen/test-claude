# Container tool (prefer docker in devcontainer, podman as fallback)
CONTAINER_TOOL ?= $(shell command -v docker 2>/dev/null || command -v podman 2>/dev/null || echo docker)

# Container image settings
IMAGE_NAME ?= quarkus-rest-client
IMAGE_TAG ?= latest
REGISTRY ?=

# Full image reference
ifdef REGISTRY
IMAGE = $(REGISTRY)/$(IMAGE_NAME):$(IMAGE_TAG)
else
IMAGE = $(IMAGE_NAME):$(IMAGE_TAG)
endif

# Kubernetes namespace
NAMESPACE ?= default

.PHONY: help build build-jvm build-native push run run-jvm run-native stop clean deploy undeploy test

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

# Build targets
build: build-jvm ## Build container image (default: JVM)

build-jvm: ## Build JVM-based container image
	$(CONTAINER_TOOL) build -t $(IMAGE_NAME):$(IMAGE_TAG) -t $(IMAGE_NAME):jvm .

build-native: ## Build native container image (GraalVM)
	$(CONTAINER_TOOL) build -f Dockerfile.native -t $(IMAGE_NAME):$(IMAGE_TAG)-native -t $(IMAGE_NAME):native .

build-all: build-jvm build-native ## Build both JVM and native images

# Push targets
push: ## Push image to registry
	$(CONTAINER_TOOL) push $(IMAGE)

push-jvm: ## Push JVM image to registry
	$(CONTAINER_TOOL) tag $(IMAGE_NAME):jvm $(REGISTRY)/$(IMAGE_NAME):jvm
	$(CONTAINER_TOOL) push $(REGISTRY)/$(IMAGE_NAME):jvm

push-native: ## Push native image to registry
	$(CONTAINER_TOOL) tag $(IMAGE_NAME):native $(REGISTRY)/$(IMAGE_NAME):native
	$(CONTAINER_TOOL) push $(REGISTRY)/$(IMAGE_NAME):native

push-all: push-jvm push-native ## Push both images to registry

# Run targets
run: run-jvm ## Run container locally (default: JVM)

run-jvm: ## Run JVM container locally
	$(CONTAINER_TOOL) run --rm -d --name $(IMAGE_NAME) -p 8080:8080 $(IMAGE_NAME):jvm
	@echo "Running at http://localhost:8080"
	@echo "OpenAPI: http://localhost:8080/q/openapi"
	@echo "Swagger UI: http://localhost:8080/q/swagger-ui"

run-native: ## Run native container locally
	$(CONTAINER_TOOL) run --rm -d --name $(IMAGE_NAME) -p 8080:8080 $(IMAGE_NAME):native
	@echo "Running at http://localhost:8080"

stop: ## Stop running container
	$(CONTAINER_TOOL) stop $(IMAGE_NAME) || true

logs: ## Show container logs
	$(CONTAINER_TOOL) logs -f $(IMAGE_NAME)

# Kubernetes targets
deploy: ## Deploy to Kubernetes using kustomize
	kubectl apply -k k8s/ -n $(NAMESPACE)

undeploy: ## Remove from Kubernetes
	kubectl delete -k k8s/ -n $(NAMESPACE) || true

deploy-kro: ## Deploy KRO ResourceGraphDefinition
	kubectl apply -f kro/resourcegraphdefinition.yaml

# Development targets
dev: ## Run in Quarkus dev mode
	./gradlew quarkusDev

test: ## Run tests
	./gradlew test

clean: ## Clean build artifacts
	./gradlew clean
	$(CONTAINER_TOOL) rmi $(IMAGE_NAME):jvm $(IMAGE_NAME):native 2>/dev/null || true

# Gradle build targets
gradle-build: ## Build with Gradle
	./gradlew build -x test

gradle-build-native: ## Build native with Gradle (requires container tool)
	./gradlew build -Dquarkus.native.enabled=true -Dquarkus.native.container-build=true -Dquarkus.native.container-runtime=$(notdir $(CONTAINER_TOOL))

# Image info
info: ## Show image information
	@echo "Container tool: $(CONTAINER_TOOL)"
	@echo "Image: $(IMAGE)"
	@echo "JVM size:"
	@$(CONTAINER_TOOL) images $(IMAGE_NAME):jvm --format "{{.Size}}" 2>/dev/null || echo "Not built"
	@echo "Native size:"
	@$(CONTAINER_TOOL) images $(IMAGE_NAME):native --format "{{.Size}}" 2>/dev/null || echo "Not built"

# Check available tools
check-tools: ## Check required tools are installed
	@echo "Checking tools..."
	@which $(notdir $(CONTAINER_TOOL)) && echo "✓ $(notdir $(CONTAINER_TOOL)) found" || echo "✗ $(notdir $(CONTAINER_TOOL)) not found"
	@which kubectl && echo "✓ kubectl found" || echo "✗ kubectl not found"
	@which java && echo "✓ java found" || echo "✗ java not found"
	@which gradle && echo "✓ gradle found" || echo "✗ gradle not found"
