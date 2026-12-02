# Practical 1: ENTRYPOINT Instruction – CloudNova Application

## 1. Project Overview

This practical demonstrates the use of the `ENTRYPOINT` and `CMD` instructions in a Containerfile.

A custom Ubuntu-based container image is created to run a CloudNova application startup script. The ENTRYPOINT instruction defines the main executable, while CMD provides default arguments to the application.

The practical also demonstrates how runtime arguments can override default CMD arguments without replacing the ENTRYPOINT.

## 2. Objectives

- Understand the purpose of the ENTRYPOINT instruction.
- Configure ENTRYPOINT using exec form.
- Understand the relationship between ENTRYPOINT and CMD.
- Pass default arguments to an application.
- Override default arguments at container runtime.
- Inspect ENTRYPOINT and CMD image metadata.
- Understand practical container startup behaviour.

## 3. Project Structure

```text
practical-1/
├── Containerfile
├── start.sh
└── README.md
```

## 4. Application Script

The `start.sh` script displays application startup information and received runtime arguments.

```bash
#!/bin/bash

echo "================================"
echo " CloudNova Application"
echo "================================"

echo "Application started!"
echo "Hostname: $(hostname)"
echo "Arguments received: $@"

while true
do
    echo "CloudNova is running..."
    sleep 10
done
```

## 5. Containerfile Implementation

```dockerfile
FROM ubuntu:24.04

WORKDIR /opt/cloudnova

COPY start.sh .

RUN chmod +x start.sh

ENTRYPOINT ["./start.sh"]

CMD ["production"]
```

### Instruction Explanation

- `FROM ubuntu:24.04`: Uses Ubuntu 24.04 as the base image.
- `WORKDIR /opt/cloudnova`: Sets the working directory inside the container.
- `COPY start.sh .`: Copies the application script into the image.
- `RUN chmod +x start.sh`: Gives execute permission to the script.
- `ENTRYPOINT ["./start.sh"]`: Configures the application script as the main executable.
- `CMD ["production"]`: Supplies the default argument to the ENTRYPOINT.

## 6. Build the Image

```bash
podman build -t cloudnova-entrypoint:v1 .
```

Verify the image:

```bash
podman images
```

## 7. Experiment A: Default Argument Execution

Run the container without specifying additional arguments:

```bash
podman run -d --name entrypoint-prod cloudnova-entrypoint:v1
```

Check container status:

```bash
podman ps
```

View application logs:

```bash
podman logs entrypoint-prod
```

Expected argument:

```text
Arguments received: production
```

**Result:** The container automatically used the default argument configured through CMD.

## 8. Experiment B: Override Default Argument with Development

```bash
podman run --rm cloudnova-entrypoint:v1 development
```

Expected argument:

```text
Arguments received: development
```

**Result:** The runtime argument replaced the default CMD argument. ENTRYPOINT remained unchanged.

## 9. Experiment C: Override Default Argument with Testing

```bash
podman run --rm cloudnova-entrypoint:v1 testing
```

Expected argument:

```text
Arguments received: testing
```

**Result:** The application received `testing` instead of the default `production` argument.

## 10. Verify Image Metadata

Inspect ENTRYPOINT:

```bash
podman image inspect cloudnova-entrypoint:v1 --format '{{.Config.Entrypoint}}'
```

Expected output:

```text
[./start.sh]
```

Inspect CMD:

```bash
podman image inspect cloudnova-entrypoint:v1 --format '{{.Config.Cmd}}'
```

Expected output:

```text
[production]
```

## 11. ENTRYPOINT vs CMD

| Feature | ENTRYPOINT | CMD |
|---|---|---|
| Purpose | Defines the main executable | Defines default command or arguments |
| Runtime arguments | Normally remains unchanged | Can be overridden |
| Common use | Application startup executable | Default application arguments |
| Exec form | JSON array | JSON array |

### How Both Instructions Work Together

The configured instructions:

```dockerfile
ENTRYPOINT ["./start.sh"]
CMD ["production"]
```

Produce the following default execution:

```bash
./start.sh production
```

When a runtime argument is provided:

```bash
podman run --rm cloudnova-entrypoint:v1 development
```

The resulting execution becomes:

```bash
./start.sh development
```

## 12. Important Learnings

1. ENTRYPOINT defines the main executable of a container.
2. CMD can provide default arguments to ENTRYPOINT.
3. Runtime arguments replace the default CMD arguments when using an exec-form ENTRYPOINT.
4. ENTRYPOINT and CMD can be combined to create flexible container startup behaviour.
5. Exec form is generally preferred for predictable process and signal handling.
6. Application scripts must have the appropriate executable permissions when executed directly.

## 13. Conclusion

Successfully built and executed a custom Ubuntu-based CloudNova container image using ENTRYPOINT and CMD.

Verified default argument execution, runtime argument overrides, and image configuration metadata.

This practical demonstrates how ENTRYPOINT and CMD work together to provide flexible and predictable container startup behaviour.
