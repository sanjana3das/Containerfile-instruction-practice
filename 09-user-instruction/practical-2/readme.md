# USER Instruction – Non-Root Container Execution

## Objective

Understand how the `USER` instruction controls the user context during image building and container runtime, and how directory ownership affects non-root container processes.

## 1. Containerfile – Initial Implementation

```dockerfile
FROM ubuntu

WORKDIR /opt/cloudnova

RUN touch app.txt

USER nobody

CMD ["sleep", "infinity"]
```

## 2. Build and Run

Build the image:

```bash
podman build -t cloudnova-user:v1 .
```

Run the container:

```bash
podman run -d --name cloudnova-user-v1 cloudnova-user:v1
```

Verify the runtime user:

```bash
podman exec cloudnova-user-v1 whoami
```

Output:

```text
nobody
```

## 3. Verify Directory Ownership

```bash
podman exec cloudnova-user-v1 ls -ld /opt/cloudnova
```

Observed ownership:

```text
drwxr-xr-x 2 root root ... /opt/cloudnova
```

The directory was owned by root because it was created before the `USER nobody` instruction.

## 4. Test Runtime File Creation

```bash
podman exec cloudnova-user-v1 touch /opt/cloudnova/runtime.txt
```

The operation failed with `Permission denied` because the `nobody` user did not have write permission in the root-owned directory.

## 5. Updated Containerfile – Ownership Fix

```dockerfile
FROM ubuntu

WORKDIR /opt/cloudnova

RUN touch app.txt

RUN chown nobody:nogroup /opt/cloudnova

USER nobody

CMD ["sleep", "infinity"]
```

The `chown` command changes the directory ownership to `nobody:nogroup` before switching the default user.

## 6. Build and Run Updated Image

Build:

```bash
podman build -t cloudnova-user:v2 .
```

Run:

```bash
podman run -d --name cloudnova-user-v2 cloudnova-user:v2
```

## 7. Verification

Check the runtime user:

```bash
podman exec cloudnova-user-v2 whoami
```

Output:

```text
nobody
```

Check directory ownership:

```bash
podman exec cloudnova-user-v2 ls -ld /opt/cloudnova
```

Observed:

```text
drwxr-xr-x 1 nobody nogroup ... /opt/cloudnova
```

Create a file as the non-root user:

```bash
podman exec cloudnova-user-v2 touch /opt/cloudnova/runtime.txt
```

Verify file ownership:

```bash
podman exec cloudnova-user-v2 ls -l /opt/cloudnova
```

Observed:

```text
-rw-r--r-- 1 root   root    0 app.txt
-rw-r--r-- 1 nobody nogroup 0 runtime.txt
```
##To Override:
podman run -d --name cloudnova-override --user root cloudnova-user:v2

verify:
podman exec cloudnova-override whoami
## 8. Key Learnings

- `USER` sets the default user for subsequent Containerfile instructions and runtime execution.
- Instructions executed before `USER` run under the previously active user, which is root by default.
- `USER` does not automatically change ownership of existing files or directories.
- `RUN chown` can configure directory ownership before switching to a non-root user.
- Running containers as non-root users improves container security by reducing unnecessary privileges.

