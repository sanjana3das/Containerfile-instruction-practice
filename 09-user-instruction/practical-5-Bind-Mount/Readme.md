# Practical 7 – Non-Root User with Bind Mounts

## Objective

Understand how file ownership and permissions affect non-root containers when accessing host directories through bind mounts.

## 1. Practical Scenario

A CloudNova container runs as the non-root user `nobody` and needs to write application logs into a host directory mounted at `/data`.

## 2. Start Container with Bind Mount

Prepare the host directory:

```bash
mkdir -p host-data
```

Run the container:

```bash
podman run -d \
  --name user-volume-demo \
  -v "$PWD/host-data:/data:Z" \
  cloudnova-copy-chown:v1
```

## 3. Verify Runtime User and Directory Permissions

Check the container user:

```bash
podman exec user-volume-demo whoami
```

Output:

```text
nobody
```

Check mounted directory permissions:

```bash
podman exec user-volume-demo ls -ld /data
```

Observed:

```text
drwx------ 2 root root ... /data
```

## 4. Reproduce the Permission Issue

Attempt to create a file:

```bash
podman exec user-volume-demo touch /data/app.log
```

Observed error:

```text
touch: setting times of '/data/app.log': Permission denied
```

### Root Cause

The container process runs as `nobody`, but the mounted host directory is owned by `root:root` with `700` permissions.

The container user does not have permission to write into the mounted directory.

## 5. Identify UID and GID

Check the host directory:

```bash
ls -ld host-data
```

Check the `nobody` user identity:

```bash
id nobody
```

Observed:

```text
uid=65534(nobody) gid=65534(nogroup) groups=65534(nogroup)
```

## 6. Fix Ownership on the Host

Change the host directory ownership to match the container user's UID and GID:

```bash
chown 65534:65534 host-data
```

Verify:

```bash
ls -ld host-data
```

## 7. Verify File Creation

Create the application log file:

```bash
podman exec user-volume-demo touch /data/app.log
```

Verify inside the container:

```bash
podman exec user-volume-demo ls -l /data
```

Verify numeric ownership on the host:

```bash
ls -ln host-data
```

The file creation succeeds because the host directory ownership now matches the container process UID and GID.

## 8. Important Concepts

### Containerfile vs Bind Mount Ownership

| Method | Purpose |
|---|---|
| `RUN chown` | Changes ownership of directories inside the image |
| `COPY --chown` | Assigns ownership while copying files into the image |
| Host `chown` | Changes ownership of the host directory |
| Podman `:U` | Recursively adjusts bind-mounted source ownership to match the container user |

### SELinux `:Z` Option

The `:Z` mount option applies a private SELinux label to the mounted content. It does not automatically fix ordinary Linux ownership or permission problems.

### Key Learnings

- Non-root containers require compatible host directory permissions when using bind mounts.
- Container usernames are not necessarily the same as host usernames.
- UID and GID mapping matters when accessing mounted files.
- Containerfile ownership changes do not automatically modify host bind mount ownership.
- Podman volume options can help manage ownership, but host-side changes should be considered carefully.


