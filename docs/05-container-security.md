# Container Security & Packaging

This document outlines the security architecture applied during the compilation of container layers and the resolution of local networking constraints during deployment.

## 📦 Multi-Stage Dockerfile Architecture

To shrink the attack surface of the production workload, the application utilizes a **multi-stage build strategy**. This design isolates the build dependencies from the final execution environment.

* **Stage 1 (The Builder):** Uses a full JDK to compile the source into a runnable `.jar`. 
* **Stage 2 (The Runtime):** Copies *only* the compiled `.jar` artifact into a slimmed-down JRE. No build tools or source code enter the production layer, radically reducing the potential exploit payload area.

---

## 🧠 Solved Technical Challenges: Registry Communication

During the execution of the `Release` pipeline, I encountered strict network security barriers.

### The Problem
The default Docker client enforces strict HTTPS protocols. In our lab network, the private registry hosted on **Sonatype Nexus (Port 8082)** operates over plain HTTP. This caused typical protocol mismatch failures:
`"http: server gave HTTP response to HTTPS client"`

### The Enterprise Mitigation (Kaniko vs. DinD)
To resolve this, we moved away from the traditional Docker-in-Docker (DinD) approach. 

* **Why avoid DinD?** DinD requires privileged mode and the mounting of the Docker socket (`/var/run/docker.sock`), which presents a significant security risk by granting the container host-level access. Furthermore, DinD adds overhead by requiring the initialization of a full Docker daemon inside the runner.
* **The Solution (Kaniko):** We migrated the release process to **Kaniko**. Kaniko is designed specifically for containerized environments; it runs in unprivileged mode, does not require the Docker daemon, and eliminates the need for dangerous socket mounts. Kaniko handles registry communication via a configuration file (`/kaniko/.docker/config.json`) where we explicitly define our lab registry as insecure.

**Configuration implemented in the pipeline:**
```yaml
# Kaniko config to allow plain-text communication with the lab registry
echo '{"insecure-registries":["$NEXUS_REGISTRY_URL:8082"]}' > /kaniko/.docker/config.json