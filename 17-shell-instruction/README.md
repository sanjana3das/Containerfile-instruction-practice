# Practical 17 – SHELL Instruction in Containerfile

## Project: CloudNova Shell Configuration

### 1. Overview

This practical demonstrates how to use the `SHELL` instruction in a Containerfile to override the default shell used by shell-form instructions.

By default, Linux Containerfiles use `/bin/sh -c` for shell-form instructions. The `SHELL` instruction allows us to configure a different shell, such as `/bin/bash`.

### 2. Objectives

- Understand the purpose of the `SHELL` instruction.
- Learn the difference between `/bin/sh` and `/bin/bash`.
- Override the default shell with Bash.
- Execute Bash-specific commands during image building.
- Verify the configured shell through build output.
- Understand shell-form and exec-form instructions.

### 3. Project Structure

```text
17-shell-instruction/
└── Containerfile
```

### 4. Containerfile Implementation

```dockerfile
FROM ubuntu:24.04

SHELL ["/bin/bash", "-c"]

RUN echo "BASH_VERSION=$BASH_VERSION" && \
    echo "BASH=$BASH"

CMD ["sleep", "infinity"]
```

### 5. Instruction Explanation

**FROM**

```dockerfile
FROM ubuntu:24.04
```

Uses Ubuntu 24.04 as the base image.

**SHELL**

```dockerfile
SHELL ["/bin/bash", "-c"]
```

Overrides the default shell used by shell-form instructions.

- `/bin/bash`: Specifies the Bash executable.
- `-c`: Tells Bash to execute the supplied command string.

**RUN**

```dockerfile
RUN echo "BASH_VERSION=$BASH_VERSION" && \
    echo "BASH=$BASH"
```

Executes commands using the configured Bash shell and displays the Bash version and executable path.

**CMD**

```dockerfile
CMD ["sleep", "infinity"]
```

Keeps the container running indefinitely.

This uses exec form, so it does not invoke the shell configured by `SHELL`.

### 6. Build the Image

Podman may use OCI format by default, which does not preserve the `SHELL` instruction in this environment.

Therefore, build using Docker image format:

```bash
podman build --format docker -t cloudnova-shell:v1 .
```

### 7. Verify Image Configuration

Inspect the image:

```bash
podman image inspect cloudnova-shell:v1
```

Search the image history for the SHELL instruction:

```bash
podman image inspect cloudnova-shell:v1 | grep -i -A 3 shell
```

Expected history entry:

```text
created_by: /bin/sh -c #(nop) SHELL ["/bin/bash","-c"]
```

Note: The history representation does not necessarily indicate which shell executed the subsequent RUN instruction. Build output is used to verify actual execution.

### 8. Verify Bash Execution

During the image build, the following output confirms that Bash executed the RUN command:

```text
BASH_VERSION=5.3.9(1)-release
BASH=/bin/bash
```

Interpretation:

- `BASH_VERSION` displays the installed Bash version.
- `BASH` identifies the Bash executable path.
- A populated Bash version confirms execution under Bash.

### 9. Default Shell vs Configured Shell

Without a SHELL instruction, shell-form commands on Linux generally use:

```bash
/bin/sh -c
```

After configuring:

```dockerfile
SHELL ["/bin/bash", "-c"]
```

Shell-form instructions use:

```bash
/bin/bash -c
```

The actual `/bin/sh` implementation depends on the base image. On Ubuntu, `/bin/sh` commonly points to Dash.

### 10. Shell Form vs Exec Form

| Instruction form | Uses configured SHELL? |
|---|---|
| `RUN echo hello` | Yes |
| `CMD echo hello` | Yes |
| `ENTRYPOINT echo hello` | Yes |
| `RUN ["echo","hello"]` | No |
| `CMD ["sleep","infinity"]` | No |
| `ENTRYPOINT ["nginx"]` | No |

Shell form invokes a shell. Exec form executes the specified executable directly.

### 11. Important Shell Concepts

**SH**

- Traditional Unix shell interface.
- Commonly used for portable POSIX-style scripts.
- Lightweight implementations include Dash and Ash.

**Bash**

- Bourne Again Shell.
- Provides arrays, functions, command history, and advanced scripting features.
- Commonly used for Linux automation and DevOps scripts.

**Zsh**

- Provides advanced completion and customization.
- Popular among developers.

**Fish**

- User-friendly interactive shell.
- Includes syntax highlighting and autosuggestions.
- Not POSIX-compatible.

**Ash**

- Lightweight shell commonly found in Alpine Linux and embedded environments.

### 12. Troubleshooting

**Warning:**

```text
SHELL is not supported for OCI image format.
Must use docker format.
```

**Solution:**

```bash
podman build --format docker -t cloudnova-shell:v1 .
```

**Issue:**

```text
can't evaluate field Shell in type *v1.ImageConfig
```

**Explanation:**

The Podman inspection template does not expose the Docker-style `.Config.Shell` field in the expected way.

Use image inspection and build output to verify the instruction instead.

### 13. Key Learnings

- The default shell for Linux shell-form Containerfile instructions is generally `/bin/sh -c`.
- The `SHELL` instruction overrides the shell used by shell-form `RUN`, `CMD`, and `ENTRYPOINT` instructions.
- Bash provides additional scripting features beyond POSIX `sh`.
- Exec-form instructions do not use the configured shell.
- Docker image format may be required to preserve SHELL metadata with Podman in certain environments.
- Image history and actual execution behavior are different verification points.

### 14. Conclusion

Successfully implemented the `SHELL` instruction in a Containerfile and configured Bash as the shell for shell-form instructions.

Verified Bash execution using the `BASH_VERSION` and `BASH` environment variables.

This practical provides a foundation for understanding shell selection, shell scripting, and container image configuration in DevOps environments.
