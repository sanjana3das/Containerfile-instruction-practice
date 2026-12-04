# Chapter 18 – ONBUILD Instruction | Podman & Containerfile

## 1. Overview

This chapter covers the `ONBUILD` instruction in Containerfiles using Podman.

ONBUILD is used to register build instructions in a parent image. These registered instructions execute automatically when a downstream (child) image is built using that parent image.

### Learning Objectives

- Understand the ONBUILD instruction.
- Understand parent and child image relationships.
- Implement ONBUILD RUN.
- Implement ONBUILD COPY.
- Implement ONBUILD ADD.
- Understand build contexts.
- Understand trigger execution order.
- Learn ONBUILD limitations and real-world use cases.
- Verify image behaviour using Podman commands.

---

# 2. What is ONBUILD?

`ONBUILD` registers an instruction that will execute later during the build of a downstream image.

### Syntax

```dockerfile
ONBUILD <instruction>
```

Example:

```dockerfile
FROM ubuntu:24.04

ONBUILD RUN echo "ONBUILD trigger executed"
```

The RUN command is registered in the parent image. It does not execute during the parent image build.

It executes when a child image uses the parent image through the FROM instruction.

### Parent and Child Relationship

```text
Parent Containerfile
        |
        v
Build Parent Image
        |
        v
ONBUILD trigger registered
        |
        v
Child Containerfile
        |
        v
FROM Parent Image
        |
        v
ONBUILD trigger executes
        |
        v
Child Image Created
```

---

# 3. Practical 1 – ONBUILD RUN

## Objective

Create a reusable Ubuntu base image that automatically executes a RUN command when a child image is built.

### Directory Structure

```text
practical-1/
├── parent/
│   └── Containerfile
└── child/
    └── Containerfile
```

## Parent Containerfile

Location:

`practical-1/parent/Containerfile`

```dockerfile
FROM ubuntu:24.04

ONBUILD RUN echo "Hello! ONBUILD trigger executed during child build"
```

### Build Parent Image

```bash
cd ~/Containerfile-instruction-practice/18-onbuild-instruction/practical-1/parent

podman build --format docker -t cloudnova-base:v1 .
```

### Child Containerfile

Location:

`practical-1/child/Containerfile`

```dockerfile
FROM cloudnova-base:v1

RUN echo "I am executing from CHILD Containerfile"
```

### Build Child Image

```bash
cd ~/Containerfile-instruction-practice/18-onbuild-instruction/practical-1/child

podman build --format docker -t cloudnova-child:v1 .
```

### Expected Behaviour

During the parent build:
- The ONBUILD instruction is registered.
- Its echo command does not execute.

During the child build:
- The registered ONBUILD RUN executes.
- The child's own RUN instruction executes afterward.

### Key Learning

ONBUILD RUN allows a parent image to register commands that automatically execute during a downstream image build.

---

# 4. Practical 2 – ONBUILD COPY

## Objective

Create a reusable NGINX base image that automatically copies an HTML file from the child build context into the NGINX web directory.

### Directory Structure

```text
practical-2-onbuild-copy/
├── parent/
│   └── Containerfile
│
└── child/
    ├── Containerfile
    └── index.html
```

## Important: index.html Location

The `index.html` file must be present inside the child directory.

Correct location:

```text
practical-2-onbuild-copy/child/index.html
```

It is not required in the parent directory.

This is because the ONBUILD COPY source is taken from the child image's build context.

## Parent Containerfile

Location:

`practical-2-onbuild-copy/parent/Containerfile`

```dockerfile
FROM nginx:latest

ONBUILD COPY index.html /usr/share/nginx/html
```

### Build Parent Image

```bash
cd ~/Containerfile-instruction-practice/18-onbuild-instruction/practical-2-onbuild-copy/parent

podman build --format docker -t cloudnova-nginx-base:v1 .
```

The parent image builds successfully without `index.html` because the COPY instruction is deferred.

## Child Containerfile

Location:

`practical-2-onbuild-copy/child/Containerfile`

```dockerfile
FROM cloudnova-nginx-base:v1
```

## Child index.html

Location:

`practical-2-onbuild-copy/child/index.html`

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

Set appropriate permissions:

```bash
chmod 644 index.html
```

Verify:

```bash
ls -l index.html
```

Expected permission:

```text
-rw-r--r--
```

## Build Child Image

```bash
cd ~/Containerfile-instruction-practice/18-onbuild-instruction/practical-2-onbuild-copy/child

podman build --no-cache --format docker -t cloudnova-web:v1 .
```

Expected build output includes:

```text
STEP 1/1: FROM cloudnova-nginx-base:v1
STEP 2/2: COPY index.html /usr/share/nginx/html
Successfully tagged localhost/cloudnova-web:v1
```

The COPY step confirms that the ONBUILD trigger executed.

## Run the Container

```bash
podman run -d --name myapp -p 8081:80 cloudnova-web:v1
```

## Verify HTML File

```bash
podman exec myapp cat /usr/share/nginx/html/index.html
```

## Test Using curl

```bash
curl http://localhost:8081
```

Expected response:

```html
<h1>Welcome to CloudNova DevOps</h1>
<p>Built using ONBUILD COPY automation.</p>
```

### Key Learning

ONBUILD COPY takes the source file from the child build context and copies it into the destination directory inside the child image.

### Important Troubleshooting

**403 Forbidden**

Reason: NGINX cannot read the HTML file because of insufficient permissions.

Solution:

```bash
chmod 644 index.html
```

Rebuild the child image and recreate the container.

**File not found during child build**

Reason: The source file is missing from the child build context.

Solution: Create `index.html` inside the child directory.

---

# 5. Practical 3 – ONBUILD ADD

## Objective

Create a reusable Ubuntu base image that automatically extracts an archive when a child image is built.

### Directory Structure

```text
practical-3-onbuild-add/
│
├── parent/
│   └── Containerfile
│
└── child/
    ├── Containerfile
    ├── index.html
    └── website.tar.gz
```

## Parent Containerfile

Location:

`practical-3-onbuild-add/parent/Containerfile`

```dockerfile
FROM ubuntu:24.04

ONBUILD ADD website.tar.gz /opt/cloudnova

CMD ["sleep","infinity"]
```

### Explanation

- FROM: Uses Ubuntu 24.04 as the base image.
- ONBUILD ADD: Registers an ADD instruction for the child build.
- website.tar.gz: Archive file expected in the child build context.
- /opt/cloudnova: Destination directory.
- CMD: Keeps the Ubuntu container running for verification.

## Build Parent Image

```bash
cd ~/Containerfile-instruction-practice/18-onbuild-instruction/practical-3-onbuild-add/parent

podman build --format docker -t cloudnova-add-base:v1 .
```

The parent build succeeds even though `website.tar.gz` is not present in the parent directory.

## Child Containerfile

Location:

`practical-3-onbuild-add/child/Containerfile`

```dockerfile
FROM cloudnova-add-base:v1
```

## Create index.html

Location:

`practical-3-onbuild-add/child/index.html`

```html
<h1>Welcome to CloudNova</h1>
<p>ONBUILD ADD extraction successful</p>
```

Set permissions:

```bash
chmod 644 index.html
```

## Create Archive Manually

Move to the child directory:

```bash
cd ~/Containerfile-instruction-practice/18-onbuild-instruction/practical-3-onbuild-add/child
```

Create the archive:

```bash
tar -cvzf website.tar.gz index.html
```

### tar Command Explanation

- `tar`: Archive utility.
- `-c`: Create an archive.
- `-v`: Verbose output.
- `-z`: Compress using gzip.
- `-f`: Specify archive filename.
- `website.tar.gz`: Archive name.
- `index.html`: File included in the archive.

Verify archive contents:

```bash
tar -tzf website.tar.gz
```

Expected output:

```text
index.html
```

Important: The archive is created manually in the child directory. It is not created by the child Containerfile.

## Build Child Image

```bash
podman build --format docker -t cloudnova-add-child:v1 .
```

Expected output includes:

```text
STEP 1/1: FROM cloudnova-add-base:v1
STEP 2/2: ADD website.tar.gz /opt/cloudnova
Successfully tagged localhost/cloudnova-add-child:v1
```

The ONBUILD ADD trigger automatically extracts the archive during the child image build.

## Run the Container

```bash
podman run -d --name myapp-add cloudnova-add-child:v1
```

## Verify Extracted File

```bash
podman exec myapp-add ls /opt/cloudnova
```

Expected output:

```text
index.html
```

Check file content:

```bash
podman exec myapp-add cat /opt/cloudnova/index.html
```

Expected output:

```html
<h1>Welcome to CloudNova</h1>
<p>ONBUILD ADD extraction successful</p>
```

### Important Learning

ONBUILD ADD can automatically extract supported local archive files into the child image.

This practical uses Ubuntu, not NGINX. Therefore, verification is performed using `podman exec` rather than curl.

---

# 6. ONBUILD COPY vs ONBUILD ADD

| Feature | ONBUILD COPY | ONBUILD ADD |
|---|---|---|
| Copy local files | Yes | Yes |
| Extract supported local archives | No | Yes |
| Download remote URLs | No | Supports HTTP(S) sources in applicable ADD implementations |
| Recommended for normal file copying | Yes | Prefer COPY when extraction is unnecessary |

Use COPY when you only need to copy files.

Use ADD when you specifically need its additional behaviour, such as supported local archive extraction.

---

# 7. ONBUILD Execution Order

Consider this parent Containerfile:

```dockerfile
FROM ubuntu:24.04

ONBUILD RUN echo "First trigger"

ONBUILD RUN echo "Second trigger"

RUN echo "Parent build instruction"
```

The parent build executes its normal RUN instruction and registers the two ONBUILD triggers.

Child Containerfile:

```dockerfile
FROM cloudnova-base:v1

RUN echo "Child instruction"
```

### Child Build Execution Order

1. Parent image is loaded.
2. First ONBUILD trigger executes.
3. Second ONBUILD trigger executes.
4. Child Containerfile's RUN instruction executes.
5. Child image build completes.

### Important Rule

ONBUILD triggers execute in the order in which they were registered, before the child image's subsequent instructions.

---

# 8. ONBUILD Limitations and Restrictions

## 1. Cannot Nest ONBUILD

Invalid:

```dockerfile
ONBUILD ONBUILD RUN echo "Hello"
```

An ONBUILD trigger cannot register another ONBUILD trigger.

## 2. FROM Cannot Be Used as a Trigger

Invalid:

```dockerfile
ONBUILD FROM nginx:latest
```

FROM is not allowed as an ONBUILD trigger.

## 3. Build-Time Mechanism

ONBUILD executes during image building, not when a container starts.

## 4. Build Context Dependency

COPY and ADD source files must be available in the downstream build context.

## 5. Trigger Inheritance

ONBUILD triggers are intended for the immediate downstream build. They are not forwarded as active triggers to grandchildren.

## 6. Hidden Build Requirements

A parent image may contain triggers that are not obvious to someone using it.

Always document the expected source files and build requirements.

---

# 9. Real-World Use Cases

### 1. Standardized Base Images

Organizations can create common base images with predefined build-time operations.

### 2. Application Build Automation

Application files can be automatically copied into a downstream image.

### 3. Reusable Build Environments

Teams can define common build-time actions in reusable parent images.

### 4. Development Team Standardization

ONBUILD can help standardize build workflows across multiple child images.

### Industry Caution

ONBUILD should be used carefully. Hidden triggers can make image builds confusing if developers are unaware of the instructions registered in the parent image.

---

# 10. Interview Questions and Answers

**Q1. What is ONBUILD?**

ONBUILD registers an instruction in a parent image that executes when a downstream image is built using that parent.

**Q2. Does ONBUILD execute during the parent image build?**

No. The instruction is registered during the parent build and executed during the downstream image build.

**Q3. Where should index.html be present for ONBUILD COPY?**

It should be present inside the child image's build context.

**Q4. What is a build context?**

A build context is the set of files and directories made available to the image builder for instructions such as COPY and ADD.

**Q5. What is the difference between ADD and COPY?**

COPY copies files and directories. ADD also supports additional behaviour, including extraction of supported local archives.

**Q6. Does ONBUILD execute when a container starts?**

No. ONBUILD is a build-time mechanism.

**Q7. What happens if a required file is missing from the child build context?**

The ONBUILD COPY or ADD instruction fails because its source file cannot be found.

**Q8. Can we use ONBUILD FROM?**

No. FROM cannot be used as an ONBUILD trigger.

**Q9. In what order are ONBUILD triggers executed?**

They execute in their registration order.

**Q10. What is a real-world use case of ONBUILD?**

Creating reusable base images with predefined build-time instructions for downstream application images.

---

# 11. Practical Summary

| Practical | Instruction | Parent Image | Child Image |
|---|---|---|---|
| Practical 1 | ONBUILD RUN | cloudnova-base:v1 | cloudnova-child:v1 |
| Practical 2 | ONBUILD COPY | cloudnova-nginx-base:v1 | cloudnova-web:v1 |
| Practical 3 | ONBUILD ADD | cloudnova-add-base:v1 | cloudnova-add-child:v1 |

## Skills Practised

- Creating reusable parent images.
- Building downstream child images.
- Registering deferred build instructions.
- Working with build contexts.
- Copying HTML files automatically.
- Creating and extracting tar.gz archives.
- Verifying images and containers using Podman.
- Testing NGINX using curl.
- Troubleshooting file permission issues.

---

# 12. Final Outcome

Successfully completed three practical exercises using the ONBUILD instruction:

1. ONBUILD RUN – Automatically execute commands during child image builds.
2. ONBUILD COPY – Automatically copy files from the child build context.
3. ONBUILD ADD – Automatically add and extract a supported archive during child image builds.

**Final Learning:** ONBUILD helps create reusable base images by registering instructions that execute automatically during downstream image builds.
