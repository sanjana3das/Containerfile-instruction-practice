# Practical 1: Containerfile LABEL Instruction

## 1. Overview

This practical demonstrates the use of the `LABEL` instruction in a Containerfile to add metadata to a container image.

The CloudNova image was built using Ubuntu 24.04 as the base image. Custom metadata was added to identify the application, version, maintainer, description, environment, and vendor.

## 2. Objectives

- Understand the purpose and syntax of LABEL.
- Add multiple metadata values to a container image.
- Build an image containing custom labels.
- Inspect image metadata using Podman.
- Understand automatically available image labels.

## 3. Project Structure

```text
practical-1/
└── Containerfile
```

## 4. Containerfile Implementation

```dockerfile
FROM ubuntu:24.04

LABEL Application="CloudNova" \
      Version="1.0.0"\
      Maintainer="Devops team"\
      Description="CloudNova containerized application" \
      Environment="Production" \
      Vendor="CloudNova Technologies"
```

## 5. LABEL Syntax

```dockerfile
LABEL key="value"
```

Multiple labels can be defined in one instruction:

```dockerfile
LABEL app="CloudNova" \
      version="1.0.0" \
      environment="production"
```

The LABEL instruction adds metadata to the image configuration. It does not directly change application execution or container runtime behavior.

## 6. Build the Image

Initial command:

```bash
podman build -t cloudnova-metadata:v1
```

Observed error:

```text
Error: no context directory and no Containerfile specified
```

### Reason

The build context was missing.

Correct command:

```bash
podman build -t cloudnova-metadata:v1 .
```

The `.` specifies the current directory as the build context.

### Successful Build Output

```text
STEP 1/2: FROM ubuntu:24.04
STEP 2/2: LABEL Application="CloudNova" Version="1.0.0" ...
COMMIT cloudnova-metadata:v1
Successfully tagged localhost/cloudnova-metadata:v1
```

## 7. Inspect Image Metadata

Inspect the complete image configuration:

```bash
podman image inspect cloudnova-metadata:v1
```

Display only the labels:

```bash
podman image inspect cloudnova-metadata:v1 --format '{{.Config.Labels}}'
```

### Verified Output

```text
map[
  Application:CloudNova
  Description:CloudNova containerized application
  Environment:Production
  Maintainer:Devops team
  Vendor:CloudNova Technologies
  Version:1.0.0
  io.buildah.version:1.33.7
  org.opencontainers.image.version:24.04
]
```

All six custom labels were successfully added and verified.

## 8. Inspect Individual Labels

Application:

```bash
podman image inspect cloudnova-metadata:v1 \
  --format '{{index .Config.Labels "Application"}}'
```

Version:

```bash
podman image inspect cloudnova-metadata:v1 \
  --format '{{index .Config.Labels "Version"}}'
```

Environment:

```bash
podman image inspect cloudnova-metadata:v1 \
  --format '{{index .Config.Labels "Environment"}}'
```

Expected outputs:

```text
CloudNova
1.0.0
Production
```

## 9. Understanding Additional Image Labels

The inspection output also contained:

| Label | Meaning |
|---|---|
| `io.buildah.version` | Buildah version metadata |
| `org.opencontainers.image.version` | Image version metadata inherited from the base image |

These were not manually declared in the custom LABEL instruction.

## 10. Key Learnings

1. LABEL adds metadata to a container image.
2. Multiple labels can be defined in a single instruction.
3. Labels are stored in the image configuration.
4. LABEL does not directly change application runtime behavior.
5. Podman image inspect can display image labels.
6. Individual labels can be retrieved using Go template expressions.
7. The build context must be specified when building an image.

## 11. Conclusion

The CloudNova image was successfully built with six custom metadata labels.

The metadata was verified using Podman's image inspection commands. This practical demonstrated how image labels help organize, identify, document, and manage container images in DevOps environments.
