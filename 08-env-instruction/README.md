# 08 – ENV Instruction: Container Environment Configuration

## 1. Introduction

The `ENV` instruction in a Containerfile is used to define environment variables that are available to subsequent build instructions and to containers created from the resulting image.

Environment variables help configure applications without hardcoding configuration values into application scripts.

For example, an application may use environment variables for:

- Application name
- Deployment environment
- Application port
- Logging level
- Application version

This practical demonstrates how to configure default environment variables, customize values during image builds using `ARG`, and override configuration at container runtime.

## 2. Understanding the ENV Instruction

### Syntax

```dockerfile
ENV KEY=VALUE
```

Example:

```dockerfile
ENV APP_NAME=CloudNova
ENV APP_PORT=8080
```

These variables become part of the image configuration and are available to containers created from that image.

### Multiple environment variables

Environment variables can be declared using separate instructions:

```dockerfile
ENV APP_NAME=CloudNova
ENV APP_ENV=development
ENV APP_PORT=8080
```

They can also be declared in a single instruction:

```dockerfile
ENV APP_NAME=CloudNova APP_ENV=development APP_PORT=8080
```

Separate instructions can make configuration easier to read and maintain.

### Runtime overrides

The `podman run -e` option allows environment variables to be overridden when a container is created.

Example:

```bash
podman run -d \
  -e APP_ENV=production \
  -e APP_PORT=9090 \
  cloudnova:v2
```

The overrides apply to that container. They do not modify the original image configuration.

## 3. Understanding the ARG Instruction

`ARG` stands for build argument.

It allows a value to be supplied during the image build process.

### Syntax

```dockerfile
ARG APP_VERSION=1.0
```

The value can be overridden during the build:

```bash
podman build --build-arg APP_VERSION=2.0 -t cloudnova:v2 .
```

In this example:

- `1.0` is the default value.
- `2.0` is supplied through the build command.
- The supplied value overrides the default during the build.

### ARG versus ENV

| Feature | ARG | ENV |
|---|---|---|
| Main purpose | Build-time configuration | Image and runtime environment configuration |
| Default value | Can be declared in the Containerfile | Can be declared in the Containerfile |
| Build-time override | `--build-arg` | Not directly through `--build-arg` |
| Available at runtime | Not automatically | Yes |
| Runtime override | Not applicable directly | `podman run -e` |

An `ARG` value is not automatically available in the running container. If an application needs the build argument at runtime, its value can be assigned to an `ENV` variable.

Example:

```dockerfile
ARG APP_VERSION=1.0
ENV APP_VERSION=$APP_VERSION
```

Here, the effective build argument value is assigned to the image's `APP_VERSION` environment variable.

**Important:** `ARG` is not a secure place to store passwords, tokens, or other secrets. Build arguments may be exposed through image build metadata, logs, or other build records.

## 4. Practical Scenario – CloudNova Configuration Management

### Objective

Create a container image for the CloudNova application with configurable environment variables.

The image should support:

1. Default application configuration.
2. Build-time customization of the application version.
3. Runtime overrides for deployment-specific configuration.
4. Verification that runtime overrides do not change the original image configuration.

### Application configuration

| Variable | Default value |
|---|---|
| APP_NAME | CloudNova |
| APP_ENV | development |
| APP_PORT | 8080 |
| LOG_LEVEL | info |
| APP_VERSION | 1.0 |

### Project structure

```text
08-env-instruction/
├── Containerfile
├── README.md
└── app/
    └── start.sh
```

## 5. Application Startup Script

The application startup script reads environment variables and displays the active configuration.

File: `app/start.sh`

```bash
#!/bin/bash

echo "================================"
echo "       CLOUDNOVA APPLICATION"
echo "================================"

echo "Application : $APP_NAME"
echo "Environment : $APP_ENV"
echo "Port        : $APP_PORT"
echo "Log Level   : $LOG_LEVEL"
echo "Version     : $APP_VERSION"

echo "================================"

echo "Application is running..."

while true
do
    sleep 30
done
```

The script reads the environment variables supplied by the container environment.

The `while` loop keeps the main process running so the container remains active.

Make the script executable before building the image:

```bash
chmod +x app/start.sh
```

## 6. Containerfile Implementation

File: `Containerfile`

```dockerfile
FROM ubuntu

WORKDIR /opt/cloudnova

ENV APP_NAME=CloudNova
ENV APP_ENV=development
ENV APP_PORT=8080
ENV LOG_LEVEL=info

ARG APP_VERSION=1.0
ENV APP_VERSION=$APP_VERSION

COPY app/start.sh .

CMD ["./start.sh"]
```

### Instruction-by-instruction explanation

**1. FROM ubuntu**

Uses the Ubuntu image as the base image.

**2. WORKDIR /opt/cloudnova**

Sets `/opt/cloudnova` as the working directory. Subsequent relative file operations use this directory.

**3. ENV APP_NAME=CloudNova**

Defines the default application name.

**4. ENV APP_ENV=development**

Sets the default deployment environment to development.

**5. ENV APP_PORT=8080**

Sets the default application port configuration.

**6. ENV LOG_LEVEL=info**

Sets the default logging level.

**7. ARG APP_VERSION=1.0**

Declares a build argument with a default value of `1.0`.

**8. ENV APP_VERSION=$APP_VERSION**

Transfers the effective build argument value into an environment variable in the image.

This makes the selected application version available to the running container.

**9. COPY app/start.sh .**

Copies the startup script into the current working directory, `/opt/cloudnova`.

**10. CMD ["./start.sh"]**

Defines the default command executed when a container starts.

## 7. Building the Image

Build the image with a customized application version:

```bash
podman build --build-arg APP_VERSION=2.0 -t cloudnova:v2 .
```

### Build command explanation

- `podman build` builds a container image.
- `--build-arg APP_VERSION=2.0` supplies the build-time argument.
- `-t cloudnova:v2` assigns the image name and tag.
- `.` specifies the current directory as the build context.

The image is created with `APP_VERSION=2.0`.

## 8. Verify the Image Configuration

Inspect the image environment variables:

```bash
podman image inspect cloudnova:v2 --format '{{.Config.Env}}'
```

### Verified output

```text
[PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin APP_NAME=CloudNova APP_ENV=development APP_PORT=8080 LOG_LEVEL=info APP_VERSION=2.0]
```

### Verification result

The output confirms:

- `APP_NAME` is `CloudNova`.
- `APP_ENV` is `development`.
- `APP_PORT` is `8080`.
- `LOG_LEVEL` is `info`.
- `APP_VERSION` is `2.0`.

The build argument successfully overrode its default value of `1.0`, and the resulting value was assigned to the image environment.

## 9. Running the Container with Runtime Overrides

Start a container using production configuration:

```bash
podman run -d --name cloudnova-v2 \
  -e APP_ENV=production \
  -e APP_PORT=9090 \
  -e LOG_LEVEL=debug \
  cloudnova:v2
```

### Run command explanation

- `podman run` creates and starts a container.
- `-d` runs it in detached mode.
- `--name cloudnova-v2` assigns a container name.
- `-e APP_ENV=production` overrides the default environment.
- `-e APP_PORT=9090` overrides the default port configuration.
- `-e LOG_LEVEL=debug` overrides the default logging level.
- `cloudnova:v2` specifies the image used to create the container.

Variables not explicitly overridden retain their image defaults.

## 10. Verify the Running Container

### Check container status

```bash
podman ps
```

The `cloudnova-v2` container should appear in the running container list.

### Check application output

```bash
podman logs cloudnova-v2
```

Expected application output:

```text
================================
       CLOUDNOVA APPLICATION
================================

Application : CloudNova
Environment : production
Port        : 9090
Log Level   : debug
Version     : 2.0

================================
Application is running...
```

This confirms that the application received the expected runtime configuration.

### Inspect container environment variables

```bash
podman inspect cloudnova-v2 --format '{{.Config.Env}}'
```

The container configuration should show:

- `APP_ENV=production`
- `APP_PORT=9090`
- `LOG_LEVEL=debug`
- `APP_VERSION=2.0`

## 11. Verify That the Original Image Was Not Modified

Inspect the image configuration again:

```bash
podman image inspect cloudnova:v2 --format '{{.Config.Env}}'
```

The image should still contain its original defaults:

```text
APP_NAME=CloudNova
APP_ENV=development
APP_PORT=8080
LOG_LEVEL=info
APP_VERSION=2.0
```

The runtime overrides apply to the created container, not to the original image.

This allows the same image to be used in development, staging, and production with different runtime configurations.

## 12. Key Learnings

1. `ENV` defines environment variables that are available to containers created from the image.
2. `ARG` provides build-time configuration.
3. `--build-arg` overrides the default value of an `ARG`.
4. `ENV APP_VERSION=$APP_VERSION` transfers the effective build argument value into the image environment.
5. `podman run -e` overrides image environment variables for an individual container.
6. Runtime overrides do not modify the original image configuration.
7. The same image can be deployed in different environments using runtime configuration.

## 13. Cleanup

Remove the container after completing the practical:

```bash
podman rm -f cloudnova-v2
```

The image can be retained for further testing:

```bash
podman images
```
