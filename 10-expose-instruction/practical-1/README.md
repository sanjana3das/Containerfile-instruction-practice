# Practical 1: EXPOSE Instruction – CloudNova Web Server

## 1. Project Overview

This practical demonstrates how to use the `EXPOSE` instruction in a Containerfile to document the network port used by a containerized NGINX web server.

A static website named **CloudNova** is served using the official NGINX image.

## 2. Objectives

- Understand the purpose of the `EXPOSE` instruction.
- Build a custom NGINX image.
- Publish container ports using Podman.
- Understand the difference between `EXPOSE`, `-p`, and `-P`.
- Verify exposed port metadata and network connectivity.

## 3. Project Structure

```text
practical-1/
├── Containerfile
├── index.html
└── README.md
```

## 4. Application Configuration

The `index.html` file contains the CloudNova static website.

```html
<!DOCTYPE html>
<html>
<head>
    <title>CloudNova</title>
</head>
<body>
    <h1>Welcome to CloudNova!</h1>
    <p>Containerized Web Application</p>
</body>
</html>
```

## 5. Containerfile Implementation

```dockerfile
FROM nginx:latest

COPY index.html /usr/share/nginx/html

RUN chmod 644 /usr/share/nginx/html/index.html

EXPOSE 80
```

### Instruction Explanation

- `FROM nginx:latest`: Uses the official NGINX image as the base image.
- `COPY`: Copies the website's HTML file into NGINX's default document root.
- `RUN chmod 644`: Ensures the HTML file is readable by the NGINX worker process.
- `EXPOSE 80`: Documents that the containerized application uses port 80.

## 6. Build the Image

```bash
podman build -t cloudnova-web:v1 .
```

Verify the image:

```bash
podman images
```

## 7. Experiment A: Run Without Port Publishing

```bash
podman run -d --name cloudnova-test cloudnova-web:v1
```

Verify:

```bash
podman ps
```

Test connectivity:

```bash
curl http://localhost:8080
```

**Result:** The connection failed because no host port was published.

This demonstrates that `EXPOSE` does not automatically publish a port.

## 8. Experiment B: Automatic Port Publishing Using -P

```bash
podman run -d --name cloudnova-auto -P cloudnova-web:v1
```

Verify the assigned port:

```bash
podman ps
podman port cloudnova-auto
```

Test the application using the dynamically assigned host port:

```bash
curl http://localhost:<assigned-host-port>
```

**Result:** Podman automatically assigned an available host port and mapped it to container port 80.

## 9. Experiment C: Custom Port Mapping Using -p

```bash
podman run -d --name cloudnova-custom -p 9090:80 cloudnova-web:v1
```

Verify:

```bash
podman ps
podman port cloudnova-custom
```

Test:

```bash
curl http://localhost:9090
```

**Result:** The website was successfully accessed through host port 9090.

## 10. Verify EXPOSE Metadata

```bash
podman image inspect cloudnova-web:v1 --format '{{.Config.ExposedPorts}}'
```

Expected output:

```text
map[80/tcp:{}]
```

This confirms that port 80 is recorded in the image configuration.

## 11. Key Learnings

| Feature | Purpose |
|---|---|
| `EXPOSE 80` | Documents the container port |
| `-p 9090:80` | Maps a specific host port to a container port |
| `-P` | Automatically publishes exposed ports using dynamically assigned host ports |

**Important:** `EXPOSE` is metadata. Actual host-to-container port publishing is performed using runtime options such as `-p` or `-P`.

## 12. Conclusion

Successfully built and deployed the CloudNova NGINX web server using Podman.

Tested three different networking scenarios and verified the exposed port metadata.

This practical demonstrates how container port documentation and runtime port publishing work together in containerized application deployments.
