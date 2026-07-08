# CI Pipeline Architecture

This document outlines the execution engine, stage definitions, and runtime environments powering the Continuous Integration (CI) infrastructure.

## ⚙️ Execution Engine: GitLab CI/CD

The pipeline is driven by declarative definitions inside `.gitlab-ci.yml`, utilizing distributed **GitLab Runners** operating with containerized execution contexts to guarantee "clean-room" environments for every build.

---

## 🧭 Pipeline Stages

The workflow is strictly segmented into four sequential stages to optimize feedback loops and block defective code early:

### 1. `.pre` / Initialization
* **Objective:** Prepare environment baselines, inject secret configurations, and execute global workspace checks before running heavy dependencies.

### 2. Test & Scan
* **Objective:** Execute static application analysis. 
* **Core Action:** Runs containerized security testing (SAST/SCA). If an issue breaks predefined risk thresholds (e.g., HIGH/CRITICAL vulnerabilities), execution terminates immediately before consuming compilation resources.

### 3. Build
* **Objective:** Compile source code and assemble raw binary components.
* **Core Action:** Executes automated Maven packaging routines (`mvn clean package`) to generate the application archive (`.jar`).

### 4. Release
* **Objective:** Immutable distribution packaging.
* **Core Action:** Triggered only on formal version milestones (Git Tags). Uses **Kaniko** to build and push the container image to the enterprise registry without requiring privileged access to the underlying host.

---

## 🏗️ Containerization with Kaniko

For the `Release` stage, the pipeline leverages **Kaniko** instead of traditional Docker-in-Docker (DinD).

### Why Kaniko?
* **Security:** Kaniko does not require the Docker daemon and does not need to run as `root`, significantly hardening our CI/CD security posture.
* **Compatibility:** It builds the image by executing every command in the `Dockerfile` in userspace, layer by layer, and pushing the resulting image directly to the registry.
* **GitOps Integration:** By pushing directly to our private **Nexus Docker Registry**, Kaniko ensures the resulting image is immediately available for **ArgoCD** to pull and deploy.

---

## 📦 Cache Strategy
To maintain high velocity, the pipeline utilizes global `cache` keys across stages:
* **Maven Cache:** Reuses the `.m2/repository` to minimize network overhead.
* **Trivy Cache:** Persists the vulnerability database to enable rapid, offline security scanning.