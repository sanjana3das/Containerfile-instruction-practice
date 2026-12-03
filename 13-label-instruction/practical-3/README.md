# Practical 3: Advanced Container Image Labels

## 1. Overview

This practical demonstrates advanced LABEL instruction concepts using Podman.

A CloudNova base image was created with custom metadata. A production image was then built using the base image to demonstrate label inheritance and overriding.

The practical also demonstrates the difference between image-level labels and container-level labels.

## 2. Objectives

- Understand OCI standard image metadata.
- Implement label inheritance from a base image.
- Override inherited labels in a child image.
- Add new metadata to production images.
- Understand image labels versus container labels.
- Apply runtime labels using Podman's `--label` option.
- Inspect and verify image and container metadata.

## 3. Project Structure

```text
practical-3/
├── Containerfile.base
└── Containerfile.production
```

## 4. Concept 1: OCI Standard Labels

OCI (Open Container Initiative) defines common metadata conventions for container images.

These standard keys help different tools and platforms identify image information consistently.

Example:

```dockerfile
LABEL org.opencontainers.image.title="CloudNova"
LABEL org.opencontainers.image.version="1.0.0"
LABEL org.opencontainers.image.description="CloudNova API application"
LABEL org.opencontainers.image.vendor="CloudNova Technologies"
LABEL org.opencontainers.image.licenses="Apache-2.0"
```

### Common OCI Metadata Keys

| Label | Purpose |
|---|---|
| `org.opencontainers.image.title` | Application or image title |
| `org.opencontainers.image.version` | Application version |
| `org.opencontainers.image.description` | Image description |
| `org.opencontainers.image.vendor` | Organization or vendor |
| `org.opencontainers.image.licenses` | License information |
| `org.opencontainers.image.source` | Source code repository |
| `org.opencontainers.image.revision` | Source control revision |

These labels provide metadata and do not directly change application runtime behavior.

## 5. Concept 2: LABEL Inheritance and Override

Labels defined in a base image are inherited by child images.

If a child image defines a label with the same key as its base image, the child image's value takes precedence.

### Base Image

The base image contains:

| Label | Value |
|---|---|
| app | CloudNova |
| environment | development |
| team | DevOps |
| vendor | CloudNova Technologies |

### Production Image

The production image inherits the base image labels and defines additional metadata.

| Label | Value |
|---|---|
| environment | production |
| version | 2.0.0 |

### Final Expected Result

| Label | Final value | Source |
|---|---|---|
| app | CloudNova | Inherited |
| environment | production | Overridden |
| team | DevOps | Inherited |
| vendor | CloudNova Technologies | Inherited |
| version | 2.0.0 | Added |

The `environment` value changes from `development` to `production` because the child image overrides the inherited label.

## 6. Base Image Implementation

File: `Containerfile.base`

```dockerfile
FROM ubuntu:24.04

LABEL app="CloudNova" \
      environment="development" \
      team="DevOps" \
      vendor="CloudNova Technologies"
```

Build the base image:

```bash
podman build -t cloudnova-base:v1 -f Containerfile.base .
```

Verify:

```bash
podman image inspect cloudnova-base:v1 \
  --format '{{.Config.Labels}}'
```

## 7. Production Image Implementation

File: `Containerfile.production`

```dockerfile
FROM localhost/cloudnova-base:v1

LABEL environment="production" \
      version="2.0.0" \
      org.opencontainers.image.title="CloudNova" \
      org.opencontainers.image.version="1.0.0" \
      org.opencontainers.image.description="CloudNova API application" \
      org.opencontainers.image.vendor="CloudNova Technologies" \
      org.opencontainers.image.licenses="Apache-2.0"
```

Build the production image:

```bash
podman build -t cloudnova-production:v1 \
  -f Containerfile.production .
```

Verify the production image:

```bash
podman image inspect cloudnova-production:v1 \
  --format '{{.Config.Labels}}'
```

## 8. Concept 3: Image LABEL vs Container LABEL

Image labels and container labels serve different purposes.

### Image-Level Labels

Defined in a Containerfile:

```dockerfile
LABEL environment="production"
```

These labels become part of the image configuration.

Inspect:

```bash
podman image inspect cloudnova-production:v1 \
  --format '{{.Config.Labels}}'
```

### Container-Level Labels

Added when creating a container:

```bash
podman run -d \
  --name cloudnova-prod-test \
  --label owner=devops \
  --label department=engineering \
  cloudnova-production:v1 sleep infinity
```

These labels apply to the individual container.

Inspect:

```bash
podman inspect cloudnova-prod-test \
  --format '{{.Config.Labels}}'
```

### Difference

| Feature | Image LABEL | Container LABEL |
|---|---|---|
| Defined in | Containerfile | Podman run command |
| Applied to | Image | Individual container |
| Purpose | Image identification | Container identification |
| Inspection | `podman image inspect` | `podman inspect` |
| Changes image metadata | Yes | No |

Adding runtime container labels does not modify the original image labels.

## 9. Verified Container Metadata

Command executed:

```bash
podman inspect cloudnova-prod-test \
  --format '{{.Config.Labels}}'
```

Observed output:

```text
map[
  app:CloudNova
  department:engineering
  environment:production
  io.buildah.version:1.33.7
  org.opencontainers.image.description:CloudNova API application
  org.opencontainers.image.licenses:Apache-2.0
  org.opencontainers.image.title:CloudNova
  org.opencontainers.image.vendor:CloudNova Technologies
  org.opencontainers.image.version:1.0.0
  owner:devops
  team:DevOps
  vendor:CloudNova Technologies
  version:2.0.0.LABEL
]
```

### Output Analysis

- `app`, `team`, and `vendor` were inherited from the base image.
- `environment` was overridden with the production value.
- `version` was added in the production image.
- OCI metadata was present in the final image.
- `owner` and `department` were added at container creation time.
- `io.buildah.version` was additional build-tool metadata.

### Troubleshooting Note

The observed output contained:

```text
version:2.0.0.LABEL
```

The expected value was:

```text
version:2.0.0
```

This indicates a possible formatting or line-continuation issue in the production Containerfile.

Verify the source:

```bash
cat Containerfile.production
```

Inspect the individual label:

```bash
podman image inspect cloudnova-production:v1 \
  --format '{{index .Config.Labels "version"}}'
```

If the value is incorrect, fix the Containerfile and rebuild the image.

## 10. Important Commands Reference

| Command | Purpose |
|---|---|
| `podman build -t NAME -f FILE .` | Build an image using a specific Containerfile |
| `podman image inspect IMAGE` | Inspect image configuration |
| `podman inspect CONTAINER` | Inspect container configuration |
| `podman images --filter label=KEY=VALUE` | Filter images by label |
| `podman run --label KEY=VALUE IMAGE` | Add a runtime container label |
| `podman rm -f CONTAINER` | Remove a container |

## 11. Cleanup

Remove the test container:

```bash
podman rm -f cloudnova-prod-test
```

The images can be retained for further experiments.

## 12. Key Learnings

1. OCI standard metadata provides common image identification conventions.
2. Child images inherit labels from their base images.
3. A child image can override an inherited label by defining the same key.
4. New labels can be added to the child image.
5. Image labels and container labels have different scopes.
6. Podman supports runtime container metadata using `--label`.
7. `podman image inspect` and `podman inspect` are used to examine different objects.
8. Metadata inspection is useful for image management, automation, and troubleshooting.

## 13. Conclusion

This practical demonstrated advanced image metadata management using Podman.

OCI metadata, label inheritance, label overriding, and runtime container labels were implemented and inspected.

These concepts are useful in production DevOps workflows for identifying, organizing, and managing container images and containers.
