# Practical 6 – podman exec --user

## Objective

Understand how to execute individual commands inside a running container using a different user without changing the container's default runtime user.

## 1. Understanding `podman exec --user`

The `--user` option allows us to specify which user should execute a command inside an already running container.

**Syntax:**

```bash
podman exec --user USER CONTAINER_NAME COMMAND
```

This overrides the user only for that particular command. It does not change the container's default user.

## 2. Practical Requirements

- Use the existing `copy-chown-demo` container.
- Verify its default runtime user.
- Execute a command as root.
- Verify that the default user remains unchanged.

## 3. Verification

### Check the default user

```bash
podman exec copy-chown-demo whoami
```

Expected output:

```text
nobody
```

### Execute a command as root

```bash
podman exec --user root copy-chown-demo whoami
```

Expected output:

```text
root
```

### Verify the default user again

```bash
podman exec copy-chown-demo whoami
```

Expected output:

```text
nobody
```

## 4. Key Learnings

- `podman exec` executes commands inside an existing running container.
- `podman exec --user root` executes an individual command as root.
- The user override applies only to that particular exec operation.
- The container's configured default user remains unchanged.
- No image rebuild or container recreation is required.

## 5. Difference Between Runtime User Options

| Command | Purpose |
|---|---|
| `USER nobody` | Sets the default user in the Containerfile |
| `podman run --user root` | Overrides the user when starting a container |
| `podman exec --user root` | Overrides the user for one exec command |


