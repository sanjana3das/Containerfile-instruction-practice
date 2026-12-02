# Practical 2: Advanced ENTRYPOINT, PID 1 & Graceful Shutdown

## 1. Overview

This practical demonstrates advanced container startup behavior using Podman and a custom CloudNova application.

The main objectives are to understand how ENTRYPOINT and CMD work together, inspect the container's process hierarchy, override ENTRYPOINT at runtime, and implement graceful shutdown using SIGTERM.

## 2. Objectives

- Understand ENTRYPOINT and CMD interaction.
- Understand exec form and shell form.
- Identify PID 1 inside a container.
- Inspect parent and child processes.
- Override ENTRYPOINT at runtime.
- Understand SIGTERM and SIGKILL.
- Implement graceful shutdown using Bash `trap`.
- Verify container exit codes.

## 3. Project Structure

```text
practical-2/
├── Containerfile
└── app.sh
```

## 4. Application Script

File: `app.sh`

```bash
#!/bin/bash

echo "CloudNova application started"
echo "PID: $$"
echo "Arguments: $@"

trap 'echo "SIGTERM received. Shutting down gracefully..."; exit 0' TERM

while true
do
    sleep 5 &
    wait $!
done
```

### Script Explanation

| Instruction | Purpose |
|---|---|
| `#!/bin/bash` | Executes the script using Bash. |
| `$$` | Displays the current Bash process ID. |
| `$@` | Displays all arguments passed to the script. |
| `trap ... TERM` | Handles the SIGTERM signal. |
| `sleep 5 &` | Starts sleep as a background child process. |
| `wait $!` | Waits for the most recently started background process. |

The `trap` instruction allows the application to execute a shutdown handler when it receives SIGTERM.

## 5. Containerfile Implementation

File: `Containerfile`

```dockerfile
FROM ubuntu:24.04

WORKDIR /opt/cloudnova

COPY app.sh .

RUN chmod +x app.sh

ENTRYPOINT ["./app.sh"]

CMD ["production"]
```

### Containerfile Explanation

| Instruction | Purpose |
|---|---|
| `FROM` | Uses Ubuntu 24.04 as the base image. |
| `WORKDIR` | Sets `/opt/cloudnova` as the working directory. |
| `COPY` | Copies `app.sh` into the image. |
| `RUN` | Makes the script executable. |
| `ENTRYPOINT` | Defines the main application. |
| `CMD` | Provides the default argument `production`. |

### ENTRYPOINT and CMD Interaction

The effective startup command is:

```bash
./app.sh production
```

If a different runtime argument is supplied:

```bash
podman run --rm cloudnova-advanced:v2 testing
```

The effective command becomes:

```bash
./app.sh testing
```

ENTRYPOINT remains unchanged, while the default CMD argument is replaced.

## 6. Build the Image

```bash
podman build -t cloudnova-advanced:v1 .
```

After implementing graceful shutdown, build the updated version:

```bash
podman build -t cloudnova-advanced:v2 .
```

Verify:

```bash
podman images
```

## 7. Start the Container

```bash
podman run -d --name cloudnova-graceful cloudnova-advanced:v2
```

Verify the running container:

```bash
podman ps
```

View application logs:

```bash
podman logs cloudnova-graceful
```

Expected output:

```text
CloudNova application started
PID: 1
Arguments: production
```

## 8. Understanding PID 1 and the Process Hierarchy

Inspect the container processes:

```bash
podman top cloudnova-graceful
```

The process hierarchy contains:

```text
USER    PID    PPID    COMMAND
root    1      0       /bin/bash ./app.sh production
root    6      1       sleep 5
```

The exact child PID may vary.

### Process Hierarchy

```text
Container
   |
   └── PID 1: Bash (app.sh)
           |
           └── Child Process: sleep 5
```

### Explanation

**PID 1 — Parent Process**

- Bash executes the `app.sh` script.
- It becomes the main process inside the container.
- It receives the container's termination signal.

**Child Process — sleep 5**

- The script starts `sleep 5` in the background.
- The sleep process is a child of Bash.
- Bash waits for it using `wait $!`.

The PID 1 process is especially important because container lifecycle and shutdown behavior depend on the main process.

## 9. Understanding Exec Form and Shell Form

ENTRYPOINT supports two formats.

### Exec Form

```dockerfile
ENTRYPOINT ["./app.sh"]
```

- Executes the specified command directly without automatically inserting `/bin/sh -c`.
- Avoids an unnecessary shell wrapper.
- Generally preferred for container startup commands.

### Shell Form

```dockerfile
ENTRYPOINT ./app.sh
```

- Runs through a shell, typically `/bin/sh -c`.
- The shell becomes part of the process hierarchy.
- Signal forwarding can become problematic if the application is not started correctly.

**Important:** Exec form does not mean that a Bash script stops using Bash. The script's shebang (`#!/bin/bash`) determines its interpreter.

## 10. Runtime ENTRYPOINT Override

Execute:

```bash
podman run --rm --entrypoint /bin/bash cloudnova-advanced:v2 -c 'echo "Custom entrypoint executed"'
```

Expected output:

```text
Custom entrypoint executed
```

The image's original ENTRYPOINT is replaced with `/bin/bash`.

Therefore, `app.sh` does not execute during this container run.

## 11. Graceful Shutdown Implementation

### Initial Problem

Before implementing the signal handler, the container was stopped using:

```bash
podman stop cloudnova-advanced
```

Observed output:

```text
WARN[0010] StopSignal SIGTERM failed to stop container
in 10 seconds, resorting to SIGKILL
```

The container exited with:

```text
Exited (137)
```

### Why Did This Happen?

Podman normally follows this shutdown sequence:

1. Sends SIGTERM to the main container process.
2. Waits for the configured stop timeout.
3. Sends SIGKILL if the process does not exit.

The original script did not handle SIGTERM correctly, so Podman eventually forced its termination.

### Solution

Added a signal handler:

```bash
trap 'echo "SIGTERM received. Shutting down gracefully..."; exit 0' TERM
```

This instructs Bash to execute the shutdown handler when it receives SIGTERM.

### Start and Stop the Updated Container

```bash
podman run -d --name cloudnova-graceful cloudnova-advanced:v2
```

Stop it:

```bash
podman stop cloudnova-graceful
```

Inspect its logs:

```bash
podman logs cloudnova-graceful
```

Expected output:

```text
CloudNova application started
PID: 1
Arguments: production
SIGTERM received. Shutting down gracefully...
```

Verify the container status:

```bash
podman ps -a
```

Check its exit code:

```bash
podman inspect cloudnova-graceful --format '{{.State.ExitCode}}'
```

Expected result:

```text
0
```

An exit code of `0` indicates that the application exited successfully after handling the shutdown signal.

## 12. Understanding SIGTERM, SIGKILL and Exit Codes

| Signal / Exit Code | Meaning |
|---|---|
| SIGTERM (15) | Requests graceful termination. |
| SIGKILL (9) | Forces immediate process termination. |
| Exit code 0 | Successful process termination. |
| Exit code 137 | Process terminated using SIGKILL (128 + 9). |

### Production Relevance

Graceful shutdown is important for applications that need to:

- Finish ongoing requests.
- Close database connections.
- Flush pending logs.
- Release resources.
- Stop background workers safely.

## 13. Inspect Image Configuration

Inspect ENTRYPOINT:

```bash
podman image inspect cloudnova-advanced:v2 --format 'Entrypoint: {{.Config.Entrypoint}}'
```

Expected:

```text
Entrypoint: [./app.sh]
```

Inspect CMD:

```bash
podman image inspect cloudnova-advanced:v2 --format 'CMD: {{.Config.Cmd}}'
```

Expected:

```text
CMD: [production]
```

These values confirm that the image stores the application startup command and its default argument.

## 14. Cleanup

Remove the containers:

```bash
podman rm cloudnova-graceful
podman rm cloudnova-advanced
```

## 15. Key Learnings

1. ENTRYPOINT defines the main container application.
2. CMD supplies default arguments or a default command.
3. Runtime arguments can replace CMD arguments when ENTRYPOINT is configured.
4. Exec form avoids automatically introducing a shell wrapper.
5. PID 1 is the main process inside the container.
6. Child processes are created by the parent process.
7. `podman top` helps inspect the container process hierarchy.
8. `--entrypoint` allows runtime replacement of the image ENTRYPOINT.
9. SIGTERM is used for graceful shutdown.
10. SIGKILL forcibly terminates a process.
11. Bash `trap` can handle termination signals.
12. Exit code 0 indicates successful shutdown, whereas 137 commonly indicates SIGKILL termination.

## 16. Conclusion

This practical demonstrated advanced ENTRYPOINT behavior, process management, PID 1, runtime command overrides, and graceful shutdown in Podman.

The application was updated to handle SIGTERM through a Bash signal handler, allowing it to terminate gracefully instead of relying on forced termination.

These concepts are essential for building reliable containerized applications and troubleshooting production container lifecycle issues.
