# ADD Instruction – Archive Extraction

## Objective
Learn how to use the ADD instruction in a Containerfile to automatically extract a supported local TAR archive during image build.

## Project Structure
```text
archive-extraction/
├── Containerfile
├── README.md
├── website/
│   ├── index.html
│   └── info.txt
└── website.tar.gz
```

## Containerfile Instructions
- Used Ubuntu as the base image.
- Set `/app` as the working directory.
- Used `ADD` to extract the local TAR archive.
- Used `ENTRYPOINT` and `CMD` to keep the container running.

## Build Image
```bash
podman build -t add-demo:v1 .
```

## Run Container
```bash
podman run -d --name add-demo add-demo:v1
```

## Verify
```bash
podman exec -it add-demo bash
ls -R /app
```

## Expected Output
```text
/app/website/
├── index.html
└── info.txt
```

## Key Learning
- ADD copies files and directories into the image.
- ADD automatically extracts supported local TAR archives.
- Archive extraction happens during image build time.
- COPY is preferred for normal file-copying operations.

**Technology:** Podman | Containerfile | Linux
