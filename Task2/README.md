# Task 2 – Containerization with Docker

## Overview

The Flask notes application developed in Task 1 is containerized using Docker.

The Docker image uses Python 3.12, installs the required dependencies, copies the application files, and runs the application using Gunicorn.

The container runs as a non-root user and exposes port 8000.

## Building the Docker image

From the `Task2` directory:

```bash
docker build --no-cache --network=host \
  -t task2-web \
  -f Dockerfile ../Task1
```

The `--network=host` option was used as a workaround for Docker bridge-network connectivity issues in the local development environment.

## Running the container

```bash
docker run -d \
  --name task2-web-test \
  -p 8000:8000 \
  task2-web
```

## Accessing the application

Open the following address in a browser:

http://localhost:8000

## Health check

```bash
curl -i http://localhost:8000/health
```

A successful response returns HTTP 200 and confirms that the application and database are available.

## Verification

The following tests were performed successfully:

- Docker image built successfully.
- Container started successfully.
- Container reported a healthy status.
- Application was accessible through the browser.
- Notes could be created and viewed.
- Health endpoint returned HTTP 200.

## AI assistance

AI assistance was used to help prepare the Docker configuration. The Docker build, container startup, health check, and application functionality were tested manually.
