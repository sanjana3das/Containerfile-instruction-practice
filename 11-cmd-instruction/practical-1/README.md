# Practical 1: CMD Instruction – CloudNova Container

## 1. Project Overview

This practical demonstrates the use of the `CMD` instruction in a Containerfile to configure the default command executed when a container starts.

A custom Ubuntu-based image runs a shell script that simulates a continuously running CloudNova application.

## 2. Objectives

- Understand the purpose of the CMD instruction.
- Configure a default container startup command.
- Implement CMD using exec form.
- Understand runtime command overrides.
- Inspect CMD metadata in a container image.
- Explore the difference between default execution and runtime overrides.

## 3. Project Structure

```text
practical-1/
├── Containerfile
├── start.sh
└── README.md
```

## 4. Application Script

The `start.sh` script displays application startup information and continuously prints a running message.

```bash
#!/bin/bash

echo "================================"
echo " Welcome to CloudNova Platform"
echo "================================"

echo "Container started successfully!"
echo "Container hostname: $(hostname)"
echo "Current user: $(whoami)"

while true
do
    echo "CloudNova application is running..."
    sleep 10
done
```

## 5. Containerfile Implementation

```dockerfile
FROM ubuntu:24.04

WORKDIR /opt/cloudnova

COPY start.sh .

CMD ["./start.sh"]
```

### Instruction Explanation

- `FROM ubuntu:24.04`: Uses Ubuntu 24.04 as the base image.
- `WORKDIR /opt/cloudnova`: Sets the working directory inside the image.
- `COPY start.sh .`: Copies the application script into the working directory.
- `CMD ["./start.sh"]`: Configures the default command to execute when the container starts.

**Note:** The source `start.sh` file must have executable permissions for this CMD configuration to work.

## 6. Build the Image

```bash
podman build -t cmd-lab:v1 .
```

Verify the image:

```bash
podman images
```

## 7. Run the Container Using Default CMD

```bash
podman run -d --name cmd-lab-v1 cmd-lab:v1
```

Check the running container:

```bash
podman ps
```

View application logs:

```bash
podman logs cmd-lab-v1
```

### Expected Output

```text
================================
 Welcome to CloudNova Platform
================================

Container started successfully!
Container hostname: <container-hostname>
Current user: root
CloudNova application is running...
```

**Result:** The container automatically executed `start.sh` using the default CMD configuration.

## 8. Verify CMD Image Metadata

```bash
podman image inspect cmd-lab:v1 --format '{{.Config.Cmd}}'
```

Expected output:

```text
[./start.sh]
```

This confirms that the default command is stored in the image configuration.

## 9. Runtime Command Override

Execute a different command during container startup:

```bash
podman run --rm cmd-lab:v1 echo "Runtime command override successful"
```

Expected output:

```text
Runtime command override successful
```

**Result:** The `echo` command executed instead of `start.sh`.

This demonstrates that a command supplied after the image name overrides the image's default CMD.

## 10. CMD Shell Form vs Exec Form

### Exec Form

```dockerfile
CMD ["./start.sh"]
```

- Uses JSON array syntax.
- Executes the specified executable directly.
- Does not automatically invoke a shell.
- Generally provides better signal-handling behaviour.

### Shell Form

```dockerfile
CMD ./start.sh
```

- Uses shell command syntax.
- Runs through the default shell, typically `/bin/sh -c`.
- Shell behaviour can affect signal delivery and process management.

**Recommendation:** Prefer exec form for application startup commands unless shell functionality is specifically required.

## 11. CMD vs RUN

| RUN | CMD |
|---|---|
| Executes during image build | Defines the default runtime command |
| Creates image layers | Stored as image configuration metadata |
| Used for installation and configuration | Used to configure container startup |

## 12. Important Learnings

1. CMD defines the default command executed when a container starts.
2. CMD does not execute during image build.
3. Runtime commands can override the default CMD.
4. CMD can be written in shell form or exec form.
5. An image can contain multiple CMD instructions in its build file, but only the last effective CMD instruction determines the default command.
6. Exec form is generally preferred for predictable process and signal handling.

## 13. Conclusion

Successfully built and executed a custom Ubuntu-based container image using the CMD instruction.

Verified default command execution, image CMD metadata, and runtime command override behaviour.

This practical establishes the foundation for understanding container startup processes and the relationship between CMD and ENTRYPOINT.
