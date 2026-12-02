# Practical 3 – COPY --chown Instruction

## Objective

Understand how to assign file ownership during the image build process using the `COPY --chown` option.

## 1. Understanding COPY --chown

The `COPY --chown` option allows us to specify the user and group ownership of files while copying them from the build context into the container image.

**Syntax:**

```dockerfile
COPY --chown=user:group source destination
```

Unlike normal `COPY`, ownership is assigned during the copy operation itself, without requiring a separate `RUN chown` command.

## 2. Practical Requirements

- Use Ubuntu as the base image.
- Set `/opt/cloudnova` as the working directory.
- Copy application files into the working directory.
- Assign ownership to `nobody:nogroup` during copying.
- Run the container as the non-root user `nobody`.
- Keep the container running for verification.

## 3. Containerfile Solution

```dockerfile
FROM ubuntu

WORKDIR /opt/cloudnova

COPY --chown=nobody:nogroup . .

USER nobody

CMD ["sleep", "infinity"]
```

### Instruction Explanation

- `FROM ubuntu`: Uses Ubuntu as the base image.
- `WORKDIR /opt/cloudnova`: Sets the working directory.
- `COPY --chown=nobody:nogroup . .`: Copies build-context files and assigns ownership to `nobody:nogroup`.
- `USER nobody`: Sets the default runtime user.
- `CMD ["sleep","infinity"]`: Keeps the container running.

## 4. Build Image

```bash
podman build -t cloudnova-copy-chown:v1 .
```

## 5. Run Container

```bash
podman run -d --name copy-chown-demo cloudnova-copy-chown:v1
```

## 6. Verification

Check the runtime user:

```bash
podman exec copy-chown-demo whoami
```

Output:

```text
nobody
```

Check file ownership:

```bash
podman exec copy-chown-demo ls -l /opt/cloudnova
```

Observed output:

```text
-rw------- 1 nobody nogroup 105 Containerfile
-rw------- 1 nobody nogroup  36 app.txt
```

Verify application file content:

```bash
podman exec copy-chown-demo cat /opt/cloudnova/app.txt
```

Output:

```text
CloudNova application configuration
```

## 7. Key Learnings

- `COPY --chown` assigns ownership during the copy operation.
- It avoids an additional `RUN chown` instruction.
- The specified user and group must be available in the image when using names.
- `USER` controls the default user for subsequent instructions and runtime execution.
- `COPY . .` copies all non-excluded build-context files, so production images should copy only required application files.

