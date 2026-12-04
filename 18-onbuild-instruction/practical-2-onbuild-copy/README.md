# Practical 2: ONBUILD COPY – CloudNova NGINX Base Image

## 1. Objective

The objective of this practical is to understand and implement the Dockerfile/Containerfile `ONBUILD COPY` instruction using Podman.

We create a reusable NGINX base image that automatically copies an HTML file into the NGINX web directory when a child image is built from it.

## 2. What is ONBUILD?

`ONBUILD` is a Containerfile instruction that registers another instruction to be executed later.

The registered instruction does not execute while building the parent image. It executes when a child image uses the parent image through the `FROM` instruction.

### Syntax

```dockerfile
ONBUILD <instruction>
```

Example:

```dockerfile
ONBUILD COPY index.html /usr/share/nginx/html/
```

This registers a COPY instruction that executes during the child image build.

## 3. Project Directory Structure

```text
practical-2-onbuild-copy/
│
├── README.md
│
├── parent/
│   └── Containerfile
│
└── child/
    ├── Containerfile
    └── index.html
```

### Important: Where should index.html be present?

The `index.html` file must be present inside the **child directory**, because the ONBUILD COPY instruction executes during the child image build.

Correct location:

```text
practical-2-onbuild-copy/child/index.html
```

It does not need to be present in the parent directory.

The reason is that the source file for COPY is taken from the build context of the image currently being built.

## 4. Parent Image Configuration

Location:

```text
practical-2-onbuild-copy/parent/Containerfile
```

Containerfile:

```dockerfile
FROM nginx:latest

ONBUILD COPY index.html /usr/share/nginx/html
```

### Explanation

- `FROM nginx:latest`: Uses the official NGINX image as the base image.
- `ONBUILD COPY`: Registers a deferred COPY instruction.
- `index.html`: Source file expected in the child build context.
- `/usr/share/nginx/html`: Destination directory inside the child image.

### Build the Parent Image

Move into the parent directory:

```bash
cd ~/Containerfile-instruction-practice/18-onbuild-instruction/practical-2-onbuild-copy/parent
```

Build:

```bash
podman build --format docker -t cloudnova-nginx-base:v1 .
```

The parent image builds successfully even though `index.html` is not present in the parent directory.

This happens because the COPY instruction is registered for later execution rather than executed during the parent build.

## 5. Child Image Configuration

Location:

```text
practical-2-onbuild-copy/child/Containerfile
```

Containerfile:

```dockerfile
FROM cloudnova-nginx-base:v1
```

The child image uses the custom parent image as its base.

## 6. Create the HTML File

Location:

```text
practical-2-onbuild-copy/child/index.html
```

HTML content:

```html
<!DOCTYPE html>
<html>
<head>
    <title>CloudNova DevOps</title>
</head>
<body>
    <h1>Welcome to CloudNova DevOps</h1>
    <p>Built using ONBUILD COPY automation.</p>
</body>
</html>
```

### Important: File Permissions

Set appropriate read permissions:

```bash
chmod 644 index.html
```

Verify:

```bash
ls -l index.html
```

Expected permissions:

```text
-rw-r--r--
```

This allows the NGINX worker process to read the HTML file.

## 7. Build the Child Image

Move into the child directory:

```bash
cd ~/Containerfile-instruction-practice/18-onbuild-instruction/practical-2-onbuild-copy/child
```

Build:

```bash
podman build --no-cache --format docker -t cloudnova-web:v1 .
```

### What happens during this build?

1. Podman reads the child Containerfile.
2. It encounters `FROM cloudnova-nginx-base:v1`.
3. The parent image's registered ONBUILD trigger executes.
4. The `index.html` file is copied from the child build context.
5. The file is placed inside `/usr/share/nginx/html`.
6. The child image is created as `cloudnova-web:v1`.

Expected build output includes:

```text
STEP 1/1: FROM cloudnova-nginx-base:v1
STEP 2/2: COPY index.html /usr/share/nginx/html
Successfully tagged localhost/cloudnova-web:v1
```

The COPY step confirms that the ONBUILD trigger executed.

## 8. Run the Child Container

Start the container:

```bash
podman run -d --name myapp -p 8081:80 cloudnova-web:v1
```

### Command Explanation

- `podman run`: Creates and starts a container.
- `-d`: Runs the container in detached mode.
- `--name myapp`: Assigns the container name.
- `-p 8081:80`: Maps host port 8081 to container port 80.
- `cloudnova-web:v1`: Specifies the image to run.

## 9. Verify the Copied HTML File

Check the file inside the container:

```bash
podman exec myapp cat /usr/share/nginx/html/index.html
```

Expected output:

```html
<h1>Welcome to CloudNova DevOps</h1>
<p>Built using ONBUILD COPY automation.</p>
```

## 10. Test the NGINX Website Using curl

Run:

```bash
curl http://localhost:8081
```

Expected response contains:

```html
<h1>Welcome to CloudNova DevOps</h1>
<p>Built using ONBUILD COPY automation.</p>
```

This confirms that NGINX is serving the HTML file successfully.

## 11. Understanding Parent and Child Build Contexts

This is the most important concept in this practical.

### Parent Build

```text
parent/
└── Containerfile
```

The parent build registers:

```dockerfile
ONBUILD COPY index.html /usr/share/nginx/html
```

The parent does not need the HTML file.

### Child Build

```text
child/
├── Containerfile
└── index.html
```

When the child image is built, the registered trigger executes.

The source `index.html` is taken from the child build context, not the parent directory.

### Build Context Rule

The final `.` in this command:

```bash
podman build -t cloudnova-web:v1 .
```

represents the current directory as the build context.

Therefore, when running the command from the `child` directory, Podman can access the child's `index.html` file.

## 12. Common Errors and Troubleshooting

| Problem | Reason | Solution |
|---|---|---|
| `COPY` cannot find `index.html` | File missing from child build context | Create `index.html` inside `child/` |
| HTTP 403 Forbidden | NGINX cannot read the HTML file | Use `chmod 644 index.html` and rebuild |
| Website unavailable | Container is not running or port is incorrect | Check `podman ps` and port mapping |
| Old content appears | Existing container still uses an older image | Rebuild image and recreate container |
| Parent build fails because of COPY | COPY was written without ONBUILD | Register the deferred instruction using ONBUILD |

### Important Note

After changing `index.html`, rebuild the child image and recreate the container to test the updated content.

## 13. Important ONBUILD Rules

1. ONBUILD instructions are registered during the parent image build.
2. They execute during the immediate child image build.
3. The source files are taken from the child build context.
4. A parent image can contain multiple ONBUILD triggers.
5. ONBUILD triggers are not passed down as active triggers to grandchildren.
6. ONBUILD cannot be used to register another ONBUILD trigger.
7. `FROM` cannot be used as an ONBUILD trigger.
8. ONBUILD should be used carefully because it creates build-time behaviour that may not be obvious to users of the base image.

## 14. Real-World Use Cases

- Creating standardized base images for development teams.
- Automatically copying application source files into custom runtime images.
- Building reusable application-specific base images.
- Enforcing common build-time setup steps across multiple child images.

### Practical Caution

ONBUILD triggers can introduce hidden build requirements. Developers using the parent image must know which files and build-context structure are required.

## 15. Interview Questions

**Q1. What is ONBUILD?**

ONBUILD registers an instruction in a parent image that executes when a child image is built using that parent.

**Q2. Does ONBUILD execute during the parent image build?**

No. It registers the instruction for execution during a downstream child image build.

**Q3. Where should index.html be present in this practical?**

Inside the child directory, because the ONBUILD COPY instruction uses the child build context as its source.

**Q4. Why did the parent image build successfully without index.html?**

Because the COPY instruction was deferred using ONBUILD and was not executed during the parent image build.

**Q5. What is a build context?**

A build context is the set of files and directories made available to the image builder for instructions such as COPY and ADD.

**Q6. Does ONBUILD trigger automatically when a parent container is started?**

No. ONBUILD is a build-time mechanism, not a container startup mechanism.

**Q7. What happens if the child build context does not contain index.html?**

The ONBUILD COPY instruction fails because the required source file cannot be found.

## 16. Cleanup

Remove the running container:

```bash
podman rm -f myapp
```

Remove the child and parent images if they are no longer required:

```bash
podman rmi cloudnova-web:v1 cloudnova-nginx-base:v1
```

## 17. Practical Outcome

Successfully created a reusable NGINX parent image using ONBUILD COPY and built a child image that automatically copied its HTML file into the NGINX web directory.

Verified the copied file using `podman exec` and tested the website using `curl`.

**Key Learning:** ONBUILD COPY takes its source file from the child image's build context, not from the parent image's directory.
