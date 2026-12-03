# Practical 18: ONBUILD Instruction in Podman

## Overview

This practical demonstrates how the `ONBUILD` instruction works in a Containerfile using Podman.

The `ONBUILD` instruction registers a deferred build trigger in a parent image. The registered instruction executes automatically when another image uses that parent image as its base image.

## Objectives

- Understand the difference between `RUN` and `ONBUILD RUN`.
- Build a reusable parent image.
- Register an ONBUILD trigger in the parent image.
- Build a child image using the parent image.
- Verify the execution order of ONBUILD and child instructions.

## Directory Structure

```text
18-onbuild-instruction/
├── parent/
│   └── Containerfile
└── child/
    └── Containerfile
```

## Step 1: Create Project Directories

```bash
cd ~/Containerfile-instruction-practice

mkdir -p 18-onbuild-instruction/parent
mkdir -p 18-onbuild-instruction/child

cd 18-onbuild-instruction
```

## Step 2: Create Parent Containerfile

Navigate to the parent directory:

```bash
cd parent
```

Create the Containerfile:

```dockerfile
FROM ubuntu:24.04

ONBUILD RUN echo "Hello! ONBUILD trigger executed during child build"
```

### Explanation

- `FROM ubuntu:24.04`: Uses Ubuntu 24.04 as the base image.
- `ONBUILD RUN`: Registers a RUN instruction that will execute when a child image is built from this parent image.

## Step 3: Build the Parent Image

```bash
podman build --format docker -t cloudnova-base:v1 .
```

The parent image is created with the registered ONBUILD trigger.

**Important:** The ONBUILD command does not execute during the parent image build.

## Step 4: Inspect the Parent Image

```bash
podman image inspect cloudnova-base:v1
```

To search for ONBUILD-related information:

```bash
podman image inspect cloudnova-base:v1 | grep -i -A 5 onbuild
```

This helps verify the registered trigger in the image configuration or metadata.

## Step 5: Create Child Containerfile

Navigate to the child directory:

```bash
cd ../child
```

Create the child Containerfile:

```dockerfile
FROM cloudnova-base:v1

RUN echo "I am executing from CHILD Containerfile"
```

### Explanation

- `FROM cloudnova-base:v1`: Uses the previously created parent image.
- `RUN`: Executes a command during the child image build.

## Step 6: Build the Child Image

```bash
podman build --format docker -t cloudnova-child:v1 .
```

During this build, two commands execute:

1. The parent's registered ONBUILD trigger.
2. The child's own RUN instruction.

Expected messages:

```text
Hello! ONBUILD trigger executed during child build
I am executing from CHILD Containerfile
```

## Step 7: Verify Images

```bash
podman images
```

Expected images:

```text
cloudnova-base     v1
cloudnova-child    v1
```

## Execution Flow

```text
Parent Containerfile
        |
        v
Build Parent Image
        |
        v
Register ONBUILD Trigger
        |
        v
Child Containerfile
        |
        v
FROM cloudnova-base:v1
        |
        v
Execute Parent ONBUILD Trigger
        |
        v
Execute Child RUN Instruction
        |
        v
Build Child Image
```

## Key Learnings

| Instruction | Execution |
|---|---|
| `RUN` | Executes during the current image build |
| `ONBUILD RUN` | Registers a trigger for a subsequent child image build |
| `FROM` | Defines the base image |
| Child `RUN` | Executes during the child image build |

## Real-World Use Cases

- Creating reusable application base images.
- Standardizing build steps across development teams.
- Automatically executing common setup instructions in downstream images.
- Creating language-specific or runtime-specific base images.

## Important Notes

- ONBUILD triggers execute when the parent image is used as a base image in a subsequent build.
- The trigger executes before the child Containerfile's own subsequent instructions.
- ONBUILD triggers are consumed by the immediate child build and are not forwarded to further descendants.
- ONBUILD cannot be used to register another ONBUILD trigger or execute a FROM instruction.

## Conclusion

Successfully created a parent image with an ONBUILD RUN trigger and a child image that automatically executed the registered instruction.

This practical demonstrates how ONBUILD can help create reusable and standardized container base images.

**Technology:** Podman, Containerfile, Ubuntu 24.04
