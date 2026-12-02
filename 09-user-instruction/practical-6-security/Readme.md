# Practical 8 – Production Container Security

## 1. Objective

The objective of this practical is to understand and implement production-level container security using Podman.

We will configure a container to run with a non-root user and apply additional runtime security restrictions to reduce the container's attack surface.

### Security Controls Implemented

- Non-root user (`nobody`)
- Drop all Linux capabilities
- Disable privilege escalation
- Read-only root filesystem

## 2. Project Structure

```text
practical-8-security/
│
├── Containerfile
└── README.md
```

## 3. Understanding the Requirements

| Requirement | Purpose |
|---|---|
| `USER nobody` | Runs container processes as a non-root user. |
| `--cap-drop=ALL` | Removes all Linux capabilities from the container. |
| `no-new-privileges` | Prevents processes from gaining additional privileges. |
| `--read-only` | Makes the container's root filesystem read-only. |

## 4. Containerfile Implementation

Create a file named `Containerfile`.

```dockerfile
FROM ubuntu:24.04

WORKDIR /opt/cloudnova

USER nobody

CMD ["sleep", "infinity"]
```

### Instruction Explanation

**FROM ubuntu:24.04**

Uses Ubuntu 24.04 as the base image.

**WORKDIR /opt/cloudnova**

Sets the working directory inside the container. If the directory does not exist, it is automatically created during the image build.

**USER nobody**

Configures the default user for subsequent container execution.

**CMD ["sleep", "infinity"]**

Keeps the container running in the background for security testing.

## 5. Build the Container Image

Build the image using:

```bash
podman build -t cloudnova-secure:v1 .
```

Verify the image:

```bash
podman images
```

Expected image:

```text
cloudnova-secure    v1
```

## 6. Verify the Default User

Inspect the image configuration:

```bash
podman image inspect cloudnova-secure:v1
```

Run a temporary container to verify the default user:

```bash
podman run --rm cloudnova-secure:v1 whoami
```

Expected output:

```text
nobody
```

This confirms that the image is configured to run as a non-root user by default.

## 7. Run the Production-Secured Container

Start the container with additional runtime security restrictions:

```bash
podman run -d \
  --name cloudnova-secure \
  --user nobody \
  --cap-drop=ALL \
  --security-opt=no-new-privileges \
  --read-only \
  cloudnova-secure:v1
```

### Command Explanation

| Option | Description |
|---|---|
| `-d` | Runs the container in detached mode. |
| `--name` | Assigns a name to the container. |
| `--user nobody` | Runs the container as nobody. |
| `--cap-drop=ALL` | Drops all Linux capabilities. |
| `--security-opt=no-new-privileges` | Prevents privilege escalation. |
| `--read-only` | Enables a read-only root filesystem. |

Verify the running container:

```bash
podman ps
```

## 8. Runtime Security Verification

### Test 1: Verify the Runtime User

```bash
podman exec cloudnova-secure whoami
```

Expected output:

```text
nobody
```

Result: The container process executes under the non-root user.

### Test 2: Test the Read-Only Filesystem

Attempt to create a file:

```bash
podman exec cloudnova-secure touch /opt/cloudnova/test.txt
```

Expected output:

```text
touch: cannot touch '/opt/cloudnova/test.txt': Read-only file system
```

Result: The container cannot modify its read-only root filesystem.

## 9. Inspect Container Security Configuration

Inspect the complete container configuration:

```bash
podman inspect cloudnova-secure
```

Verify the following settings:

| Configuration | Expected Value |
|---|---|
| User | `nobody` |
| Read-only root filesystem | `true` |
| Capabilities | All capabilities dropped |
| Security options | `no-new-privileges` enabled |

## 10. Production Security Considerations

A read-only root filesystem improves container security, but applications may still require writable locations for logs, temporary files, caches, or application data.

In production environments, dedicated writable volumes or temporary filesystems should be configured only for the required paths.

Additional security practices include:

- Run applications as non-root users.
- Apply the principle of least privilege.
- Drop unnecessary Linux capabilities.
- Prevent privilege escalation.
- Use read-only root filesystems wherever practical.
- Avoid unnecessary writable directories.

## 11. Key Learnings

After completing this practical, I learned:

1. How to configure a non-root user using the `USER` instruction.
2. How to apply runtime security restrictions using Podman.
3. How Linux capabilities affect container privileges.
4. How `no-new-privileges` helps prevent privilege escalation.
5. How read-only root filesystems restrict unauthorized modifications.
6. How to verify container security configurations.

## 12. Conclusion

Successfully built and deployed a production-secured container using Podman.

The container ran as a non-root user with all Linux capabilities dropped, privilege escalation disabled, and a read-only root filesystem enabled.

This practical demonstrated how Containerfile instructions and runtime security configurations work together to improve container security.
