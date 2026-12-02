# USER Instruction – Podman Practical

## Objective
Understand how the `USER` instruction sets the default user for subsequent Containerfile instructions and container runtime execution.

## Containerfile

```dockerfile
FROM ubuntu

WORKDIR /opt/cloudnova

RUN touch app.txt

USER nobody

CMD ["sleep", "infinity"]
```

## Build Image

```bash
podman build -t cloudnova-user:v1 .
```

## Run Container

```bash
podman run -d --name cloudnova-user cloudnova-user:v1
```

## Verification

Check the user running inside the container:

```bash
podman exec cloudnova-user whoami
podman exec cloudnova-user id
```

Check file ownership:

```bash
podman exec cloudnova-user ls -l /opt/cloudnova
```

## Key Learnings

- `WORKDIR` creates the working directory before subsequent instructions execute.
- `RUN touch app.txt` executes as root because it appears before `USER nobody`.
- `USER nobody` changes the default user for subsequent instructions and the runtime process.
- The `USER` instruction does not change ownership of previously created files.
- File ownership and runtime user permissions are important when running containers as non-root users.

## Cleanup

```bash
podman rm -f cloudnova-user
```

