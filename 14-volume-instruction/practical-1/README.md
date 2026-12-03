# Practical 1: Persistent Storage Using VOLUME and Named Volumes

## 1. Overview

This practical demonstrates persistent storage management in Podman using the Containerfile `VOLUME` instruction and named volumes.

A CloudNova container image was created with `/opt/cloudnova/data` declared as a volume mount point. A named volume was attached to this directory to ensure application data survives container deletion and recreation.

## 2. Objectives

- Understand the Containerfile `VOLUME` instruction.
- Declare a persistent storage mount point.
- Create and manage named volumes using Podman.
- Mount a named volume inside a container.
- Store application data in persistent storage.
- Verify data persistence after container deletion.
- Inspect volume mount configuration.
- Understand container writable layers versus persistent volumes.

## 3. Project Structure

```text
practical-1/
└── Containerfile
```

## 4. Containerfile Implementation

File: `Containerfile`

```dockerfile
FROM ubuntu

VOLUME /opt/cloudnova/data

CMD ["sleep", "infinity"]
```

### Instruction Explanation

| Instruction | Purpose |
|---|---|
| `FROM ubuntu` | Uses Ubuntu as the base image |
| `VOLUME` | Declares a persistent storage mount point |
| `CMD` | Keeps the container running |

The `VOLUME` instruction declares `/opt/cloudnova/data` as a mount point in the image.

Podman can automatically create an anonymous volume for this location when no explicit mount is provided.

## 5. Build the Image

Command:

```bash
podman build -t cloudnova-volume:v1 .
```

Build output:

```text
STEP 1/3: FROM ubuntu
STEP 2/3: VOLUME /opt/cloudnova/data
STEP 3/3: CMD ["sleep","infinity"]
COMMIT cloudnova-volume:v1

Successfully tagged localhost/cloudnova-volume:v1
```

Verify the image:

```bash
podman images
```

Observed image:

```text
REPOSITORY                  TAG
localhost/cloudnova-volume  v1
docker.io/library/ubuntu    latest
```

## 6. Create a Named Volume

A named volume was created to store CloudNova application data independently of the container lifecycle.

Command:

```bash
podman volume create cloudnova-prod-data
```

Output:

```text
cloudnova-prod-data
```

The named volume can be reused by multiple containers.

## 7. Run the Container with a Named Volume

Command:

```bash
podman run -d \
  --name cloudnova-prod \
  -v cloudnova-prod-data:/opt/cloudnova/data \
  cloudnova-volume:v1
```

### Command Explanation

| Option | Purpose |
|---|---|
| `-d` | Runs the container in detached mode |
| `--name` | Assigns a container name |
| `-v` | Mounts a volume |
| `cloudnova-prod-data` | Named volume |
| `/opt/cloudnova/data` | Container mount destination |

The named volume is mounted at `/opt/cloudnova/data` inside the container.

## 8. Create Application Data

Access the running container:

```bash
podman exec -it cloudnova-prod bash
```

Navigate to the mounted directory:

```bash
cd /opt/cloudnova/data
```

Create a test file:

```bash
echo "hello fron sanjana" > test.txt
```

Verify the file:

```bash
ls
cat test.txt
```

Observed output:

```text
test.txt
```

```text
hello fron sanjana
```

The file was successfully written to the mounted volume.

## 9. Verify Container Lifecycle

The main objective was to verify whether application data survives container deletion.

### Step 1: Stop the Container

```bash
podman stop cloudnova-prod
```

### Step 2: Remove the Container

```bash
podman rm cloudnova-prod
```

The container was deleted.

The named volume was not explicitly removed.

### Step 3: Recreate the Container

```bash
podman run -d \
  --name cloudnova-prod \
  -v cloudnova-prod-data:/opt/cloudnova/data \
  cloudnova-volume:v1
```

A new container was created using the same named volume.

### Step 4: Verify Previous Data

```bash
podman exec cloudnova-prod ls /opt/cloudnova/data
```

Output:

```text
test.txt
```

Read the file:

```bash
podman exec cloudnova-prod \
  cat /opt/cloudnova/data/test.txt
```

Output:

```text
hello fron sanjana
```

**Result:** The previously stored data was successfully recovered after deleting and recreating the container.

This confirms that the named volume exists independently of the container lifecycle.

## 10. Inspect Volume Configuration

List available volumes:

```bash
podman volume ls
```

Observed output:

```text
DRIVER      VOLUME NAME
local       cloudnova-prod-data
```

Inspect the container's mount configuration:

```bash
podman inspect cloudnova-prod \
  --format '{{json .Mounts}}'
```

Observed output:

```json
[
  {
    "Type": "volume",
    "Name": "cloudnova-prod-data",
    "Source": "/var/lib/containers/storage/volumes/cloudnova-prod-data/_data",
    "Destination": "/opt/cloudnova/data",
    "Driver": "local",
    "Mode": "",
    "Options": [
      "nosuid",
      "nodev",
      "rbind"
    ],
    "RW": true,
    "Propagation": "rprivate"
  }
]
```

### Mount Output Explanation

| Field | Meaning |
|---|---|
| `Type` | Mount type; volume in this case |
| `Name` | Name of the mounted volume |
| `Source` | Actual storage location on the host |
| `Destination` | Mount point inside the container |
| `Driver` | Volume storage driver |
| `RW` | Indicates read/write access |
| `Propagation` | Mount propagation configuration |

## 11. Important Troubleshooting Note

During the practical, a file was initially created outside the declared volume directory:

```bash
touch /opt/cloudnova/customer-data.db
```

However, the declared volume path was:

```text
/opt/cloudnova/data
```

The file created outside this directory was stored in the container's writable layer, not in the named volume.

The correct location would be:

```bash
touch /opt/cloudnova/data/customer-data.db
```

To write content into the file:

```bash
echo "CloudNova customer data" \
  > /opt/cloudnova/data/customer-data.db
```

This distinction is important because data in the container writable layer is removed with the container, whereas named volume data normally survives container deletion.

## 12. Important Podman Commands

| Command | Purpose |
|---|---|
| `podman volume create NAME` | Creates a named volume |
| `podman volume ls` | Lists volumes |
| `podman volume inspect NAME` | Inspects volume details |
| `podman volume rm NAME` | Removes a volume |
| `podman run -v NAME:/PATH IMAGE` | Mounts a named volume |
| `podman inspect CONTAINER` | Inspects container configuration |
| `podman exec CONTAINER COMMAND` | Executes a command inside a container |
| `podman stop CONTAINER` | Stops a container |
| `podman rm CONTAINER` | Removes a container |

## 13. Key Learnings

1. The `VOLUME` instruction declares a mount point in an image.
2. Named volumes provide storage independent of a container's writable layer.
3. Podman manages named volume storage on the host.
4. The `-v` option attaches a volume to a container.
5. Removing a container does not normally remove its named volumes.
6. The same named volume can be reused by a newly created container.
7. `podman inspect` helps verify mount configuration.
8. Application data must be written inside the mounted directory to benefit from volume persistence.

## 14. Conclusion

This practical successfully demonstrated persistent storage using the Containerfile `VOLUME` instruction and Podman named volumes.

CloudNova application data was created inside a mounted volume, the original container was stopped and deleted, and a new container was created using the same volume.

The original data remained accessible, demonstrating persistent storage across container recreation.

This is an essential concept for stateful containerized workloads such as databases, application uploads, and persistent application data.
