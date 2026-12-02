# 07 – WORKDIR Instruction

## 1. Introduction

The `WORKDIR` instruction sets the working directory for subsequent instructions in a Containerfile.

It provides a consistent location where commands execute and files are created inside the container image.

If the specified directory does not exist, the container builder creates it automatically.

### Syntax

```dockerfile
WORKDIR <directory-path>
```

### Example

```dockerfile
FROM ubuntu

WORKDIR /opt/cloudnova

RUN touch app.txt
```

**Explanation:**

- `FROM ubuntu` – Uses Ubuntu as the base image.
- `WORKDIR /opt/cloudnova` – Sets `/opt/cloudnova` as the working directory.
- `RUN touch app.txt` – Creates `app.txt` inside `/opt/cloudnova`.

## 2. Understanding Multiple WORKDIR Instructions

A Containerfile can contain multiple `WORKDIR` instructions.

An absolute path starts from the root directory, whereas a relative path is resolved against the previous working directory.

### Example

```dockerfile
WORKDIR /opt/cloudnova
WORKDIR logs
```

The final working directory becomes:

```text
/opt/cloudnova/logs
```

Subsequent instructions execute relative to this directory.

## 3. Practical Lab – CloudNova Directory Structure

### Objective

Create a directory structure inside an Ubuntu-based container using multiple WORKDIR instructions.

### Requirements

1. Use Ubuntu as the base image.
2. Set `/opt/cloudnova` as the initial working directory.
3. Create `app.txt` inside `/opt/cloudnova`.
4. Set another working directory named `logs` using a relative path.
5. Create `server.log` inside the logs directory.
6. Keep the container running.

## 4. My Solution

### Containerfile

```dockerfile
FROM ubuntu

WORKDIR /opt/cloudnova

RUN touch app.txt

WORKDIR logs

RUN touch server.log

ENTRYPOINT ["sleep"]
CMD ["infinity"]
```

### Instruction Breakdown

| Instruction | Purpose |
|---|---|
| `FROM ubuntu` | Selects the base image |
| `WORKDIR /opt/cloudnova` | Sets the initial working directory |
| `RUN touch app.txt` | Creates app.txt in the initial directory |
| `WORKDIR logs` | Changes the working directory to `/opt/cloudnova/logs` |
| `RUN touch server.log` | Creates server.log inside logs |
| `ENTRYPOINT ["sleep"]` | Defines the container's main executable |
| `CMD ["infinity"]` | Provides the default argument to keep it running |

## 5. Build the Image

```bash
podman build -t workdir-demo .
```

This command builds the container image using the Containerfile in the current build context.

## 6. Run the Container

```bash
podman run -d --name workdir-demo workdir-demo
```

The `-d` option runs the container in detached mode.

## 7. Verify the Deployment

Check the running container:

```bash
podman ps
```

Access the container:

```bash
podman exec -it workdir-demo bash
```

Check the current working directory:

```bash
pwd
```

Expected output:

```text
/opt/cloudnova/logs
```

Verify the parent directory:

```bash
cd ..
ls
```

Expected output:

```text
app.txt  logs
```

Verify the logs directory:

```bash
ls logs/
```

Expected output:

```text
server.log
```

### Final Directory Structure

```text
/opt/cloudnova/
├── app.txt
└── logs/
    └── server.log
```

## 8. Key Learnings

- WORKDIR establishes the working directory for subsequent Containerfile instructions.
- It automatically creates the directory if it does not exist.
- Multiple WORKDIR instructions can be used in a single Containerfile.
- Relative paths are resolved against the previous working directory.
- RUN commands execute in the currently configured working directory.
- The final WORKDIR also becomes the default working directory when the container starts, unless overridden at runtime.

**Technologies:** Podman | Containerfile | Ubuntu | Linux
