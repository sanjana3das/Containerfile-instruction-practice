# Practical 15: STOPSIGNAL Instruction in Containerfile

## 1. Project Overview

This practical demonstrates how to use the `STOPSIGNAL` instruction in a Containerfile to configure which Linux signal is sent to the container's main process when the container is stopped.

We use Podman to build an Ubuntu-based image, configure `SIGQUIT` as the stop signal, run a container, and observe its shutdown behaviour.

**Project:** CloudNova Application  
**Image Name:** `cloudnova-app:v1`  
**Container Name:** `cloudnova-test`  
**Base Image:** `ubuntu`  
**Configured Stop Signal:** `SIGQUIT`

## 2. Learning Objectives

By completing this practical, we learn:

- What Linux process signals are.
- What the `STOPSIGNAL` instruction does.
- How to configure a custom stop signal in a Containerfile.
- How to inspect the configured stop signal.
- How Podman handles container shutdown.
- The difference between `SIGTERM`, `SIGQUIT`, and `SIGKILL`.
- Why graceful shutdown is important in production environments.

## 3. Understanding STOPSIGNAL

`STOPSIGNAL` is a Containerfile instruction used to specify the system signal that will be sent to the container's main process when the container is stopped.

When we execute:

```bash
podman stop mycontainer
```

Podman sends the configured stop signal to the container's main process.

If the process does not exit within the configured stop timeout, Podman sends `SIGKILL` to forcefully terminate it.

### Syntax

```dockerfile
STOPSIGNAL signal
```

Examples:

```dockerfile
STOPSIGNAL SIGTERM
```

```dockerfile
STOPSIGNAL SIGQUIT
```

```dockerfile
STOPSIGNAL SIGINT
```

The configured signal can be specified using a signal name or a supported signal number.

## 4. Important Linux Signals

A Linux signal is a notification sent to a process to inform it that a particular event or action is required.

| Signal | Number | Purpose |
|---|---:|---|
| SIGTERM | 15 | Requests graceful process termination |
| SIGKILL | 9 | Immediately terminates a process |
| SIGQUIT | 3 | Requests process termination; its default action includes a core dump |
| SIGINT | 2 | Interrupt signal, commonly associated with Ctrl+C |

### SIGTERM

SIGTERM requests a process to terminate.

An application can handle this signal and perform cleanup operations before exiting.

For example:
- Stop accepting new requests.
- Complete ongoing requests.
- Close database connections.
- Flush application logs.
- Exit cleanly.

### SIGKILL

SIGKILL immediately terminates a process.

Unlike SIGTERM, a process cannot catch, block, or ignore SIGKILL.

It does not provide the application with an opportunity to perform its own graceful shutdown routine.

### SIGQUIT

SIGQUIT requests process termination.

Its default action is to terminate the process and produce a core dump where supported.

In this practical, SIGQUIT is configured to demonstrate how different applications and processes respond to different shutdown signals.

## 5. Project Directory Structure

```text
15-stopsignal/
└── Containerfile
```

Create the project directory:

```bash
mkdir -p ~/Containerfile-instruction-practice/15-stopsignal

cd ~/Containerfile-instruction-practice/15-stopsignal
```

## 6. Containerfile Implementation

Create a file named `Containerfile`.

```dockerfile
FROM ubuntu

STOPSIGNAL SIGQUIT

CMD ["sleep", "infinity"]
```

### Line-by-Line Explanation

**FROM ubuntu**

Specifies Ubuntu as the base image.

**STOPSIGNAL SIGQUIT**

Configures SIGQUIT as the signal that Podman should send to the container's main process during a stop operation.

**CMD ["sleep", "infinity"]**

Starts a long-running process inside the container.

The process remains active until it receives a signal that terminates it or is otherwise stopped.

## 7. Build the Image

Build the image using:

```bash
podman build -t cloudnova-app:v1 .
```

Explanation:

- `podman build`: Builds an image from the Containerfile.
- `-t`: Assigns a name and tag to the image.
- `cloudnova-app:v1`: Image name and version.
- `.`: Uses the current directory as the build context.

The image was successfully built and tagged:

```text
Successfully tagged localhost/cloudnova-app:v1
```

## 8. Verify the Configured Stop Signal

Execute:

```bash
podman image inspect cloudnova-app:v1 --format '{{.Config.StopSignal}}'
```

Observed output:

```text
SIGQUIT
```

This confirms that the image contains the configured SIGQUIT stop signal.

## 9. Runtime Verification

### Step 1: Start the Container

```bash
podman run -d --name cloudnova-test cloudnova-app:v1
```

Explanation:

- `podman run`: Creates and starts a container.
- `-d`: Runs the container in detached mode.
- `--name`: Assigns the container name.
- `cloudnova-app:v1`: Uses the image created earlier.

### Step 2: Inspect the Container's Stop Signal

```bash
podman inspect cloudnova-test --format '{{.Config.StopSignal}}'
```

Observed output:

```text
3
```

The output is the numeric representation of SIGQUIT.

**Important:** SIGQUIT is signal number 3 on this Linux environment.

### Step 3: Stop the Container

```bash
podman stop --time 10 cloudnova-test
```

Explanation:

- `podman stop`: Requests the container to stop.
- `--time 10`: Allows up to 10 seconds for the process to exit after receiving the configured stop signal.

Observed output:

```text
WARN[0010] StopSignal SIGQUIT failed to stop container cloudnova-test in 10 seconds, resorting to SIGKILL

cloudnova-test
```

### Why Did This Happen?

The container's main process was:

```bash
sleep infinity
```

This process did not exit within the configured 10-second timeout after receiving SIGQUIT.

Podman therefore sent SIGKILL to forcefully terminate the process.

This demonstrates that configuring a stop signal does not automatically guarantee graceful shutdown. The application must handle the configured signal appropriately.

### Step 4: Verify Container Status

```bash
podman ps -a
```

Observed output:

```text
CONTAINER ID  IMAGE                       COMMAND         STATUS
fb227230dcd2  localhost/cloudnova-app:v1  sleep infinity  Exited (137)
```

The container was successfully stopped.

### Step 5: Check the Exit Code

```bash
podman inspect cloudnova-test --format '{{.State.ExitCode}}'
```

Observed output:

```text
137
```

### Understanding Exit Code 137

Linux commonly reports a process terminated by a signal using the convention:

```text
Exit Code = 128 + Signal Number
```

For SIGKILL:

```text
128 + 9 = 137
```

Therefore, exit code 137 indicates that the process was terminated using SIGKILL in this experiment.

## 10. Understanding the Complete Execution Flow

```text
Containerfile
     |
     v
STOPSIGNAL SIGQUIT
     |
     v
Build Image
     |
     v
cloudnova-app:v1
     |
     v
Start Container
     |
     v
podman stop
     |
     v
Podman sends SIGQUIT
     |
     v
sleep infinity does not exit
     |
     v
10-second timeout expires
     |
     v
Podman sends SIGKILL
     |
     v
Container exits with code 137
```

## 11. Production Use Case: Graceful Shutdown

Consider a production API application running inside a container.

When the container receives a shutdown signal, the application should ideally:

1. Stop accepting new incoming requests.
2. Allow ongoing requests to complete.
3. Close database connections.
4. Flush pending logs.
5. Release resources.
6. Exit cleanly.

This process is known as **Graceful Shutdown**.

A typical application image may use:

```dockerfile
FROM ubuntu:24.04

STOPSIGNAL SIGTERM

CMD ["./cloudnova-api"]
```

This example assumes that the application is configured to handle SIGTERM correctly.

SIGTERM is commonly used for graceful shutdown, but the application itself must implement the required signal-handling behaviour.

## 12. Important Production Considerations

- Choose a stop signal supported and handled by the application.
- SIGTERM is commonly used for application shutdown.
- Do not assume every process handles SIGQUIT or SIGTERM in the same way.
- A stop timeout determines how long the runtime waits before forcefully terminating the process.
- SIGKILL should be treated as a last resort because it does not allow application-level cleanup.
- Container startup and shutdown behaviour should be tested before production deployment.

## 13. Commands Reference

| Purpose | Command |
|---|---|
| Build image | `podman build -t cloudnova-app:v1 .` |
| Inspect image stop signal | `podman image inspect cloudnova-app:v1 --format '{{.Config.StopSignal}}'` |
| Run container | `podman run -d --name cloudnova-test cloudnova-app:v1` |
| Inspect container signal | `podman inspect cloudnova-test --format '{{.Config.StopSignal}}'` |
| Stop container | `podman stop --time 10 cloudnova-test` |
| List all containers | `podman ps -a` |
| Check exit code | `podman inspect cloudnova-test --format '{{.State.ExitCode}}'` |
| Remove container | `podman rm cloudnova-test` |

## 14. Interview Questions

**Q1. What is STOPSIGNAL?**

STOPSIGNAL is a Containerfile instruction that specifies the signal sent to the container's main process when the container is stopped.

**Q2. What is the default stop signal commonly used by container runtimes?**

SIGTERM is commonly used as the default stop signal.

**Q3. What is the difference between SIGTERM and SIGKILL?**

SIGTERM requests graceful termination and can be handled by the application. SIGKILL immediately terminates a process and cannot be caught or ignored.

**Q4. What happens if a container does not stop after receiving SIGTERM?**

If the process does not exit within the configured stop timeout, Podman can send SIGKILL to forcefully terminate it.

**Q5. What is graceful shutdown?**

Graceful shutdown is the process of safely stopping an application after completing ongoing work and releasing resources.

**Q6. Does STOPSIGNAL guarantee graceful shutdown?**

No. It only configures which signal is sent. The application must implement the appropriate signal-handling logic.

**Q7. Why did our container exit with code 137?**

Podman sent SIGKILL after SIGQUIT failed to stop the `sleep infinity` process within the configured timeout. The conventional exit status is 128 + 9 = 137.

## 15. Key Learnings

After completing this practical:

- Understood Linux process signals.
- Learned how STOPSIGNAL works.
- Configured SIGQUIT in a Containerfile.
- Built and inspected a custom container image.
- Verified the configured signal at runtime.
- Observed Podman's shutdown timeout and SIGKILL fallback.
- Understood exit code 137.
- Learned why application-level graceful shutdown matters in production.

## 16. Conclusion

The STOPSIGNAL instruction provides control over the signal used during container shutdown.

The practical demonstrated that setting a custom stop signal is only one part of the shutdown process. For reliable production deployments, the application must correctly handle the selected signal and perform graceful cleanup.
