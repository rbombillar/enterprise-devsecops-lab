# System Architecture Specification

This document provides a detailed technical breakdown of the infrastructure components, network mapping, and data flow orchestration within the Enterprise DevSecOps Lab.

## 📐 High-Level Architecture Diagram

![Architecture](assets/architecture.png)

## 🏗️ Layered Component Breakdown

### 1. Code & Code Analysis Layer
* **GitLab Core & Runner:** Acts as the centralized Version Control System (VCS) and the distributed execution engine (`GitLab Runner`) for continuous integration.
* **Semgrep SAST Engine:** Orchestrated as a containerized step within the pipeline to execute deep static application security testing against the source code.

### 2. Artifact & Container Storage Layer (Sonatype Nexus OSS)
Nexus acts as the single source of truth, isolating artifacts based on maturity and technology:
* **Maven Snapshots (`:8081/repository/maven-snapshots`):** Ephemeral Java binaries built from active feature branches.
* **Maven Releases (`:8081/repository/maven-releases`):** Immutable production-grade `.jar` binaries triggered by Git Tags.
* **Docker Private Registry (`:8082`):** Hosted registry managing immutable container image layers and version tagging.

### 3. Vulnerability Orchestration Layer
* **DefectDojo:** A centralized application security management tool. It ingests automated scan payloads from the CI pipeline, normalizes vulnerability data, deduplicates findings, and manages remediation lifecycles.

### 4. GitOps & Runtime Orchestration Layer
* **ArgoCD Engine:** A declarative, GitOps-aligned Continuous Delivery controller operating natively inside the cluster, automating deployments based on repository state.
* **Minikube Cluster:** Local single-node Kubernetes cluster simulating the enterprise production infrastructure where application pods are provisioned and managed.

---

## 🔄 End-to-End Data Flow & Network Matrix

| Step | Source Component | Destination Component | Protocol / Port | Data Payload / Action |
| :--- | :--- | :--- | :--- | :--- |
| **1** | Developer Workstation | GitLab Repository | HTTPS / SSH | `git push` (Code/Tag change) |
| **2** | GitLab Engine | GitLab CI Runner | HTTPS / gRPC | Dispatches pipeline container executors |
| **3** | CI Runner (Job) | Semgrep Container | CLI / Docker Unix Socket | Mounts workspace & triggers vulnerability analysis |
| **4** | CI Runner (Job) | DefectDojo Server | HTTP / HTTPS (API) | Pushes `semgrep.json` report via REST API token |
| **5** | CI Runner (Job) | Nexus Maven Repos | HTTP / `:8081` | Executes `mvn deploy` for binary archival |
| **6** | CI Runner (Job) | Nexus Docker Registry | HTTP / `:8082` | Performs `docker push` using customized DinD daemon |
| **7** | ArgoCD Controller | Git Manifests Repo | HTTPS | Polls repository for changes in declarative state |
| **8** | ArgoCD Controller | Nexus Docker Registry | HTTP / `:8082` | Fetches target container image layers (`docker pull`) |
| **9** | ArgoCD Controller | Minikube Cluster | Native K8s API | Syncs desired Git state with cluster live state |

---

## 🔐 Security Network Isolations & Constraints

* **Insecure Registries Handling:** To maintain an agile local development footprint without generating self-signed SSL/TLS overhead, network communication directed to port `8082` explicitly bypasses client-side HTTPS checks through strict daemon-level parameter injections (`--insecure-registry`).
* **Token-Based Handshakes:** All inter-container data transmission (Runner to DefectDojo, Runner to Nexus) is strictly enforced via ephemeral environment variables and service accounts, completely eliminating hardcoded credentials inside the codebase.