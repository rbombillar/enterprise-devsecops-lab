# Git Workflow & Branching Strategy

This document details the branching model and automation triggers enforced across the repository to ensure isolation, traceability, and immutable releases.

## 🌿 Branching Model

We follow a structured **Trunk-Based Development** approach tailored for automated DevSecOps lifecycles:

### 1. Feature Branches (`feature/*`)
* **Purpose:** Daily development, dependency updates, and security experimentation.
* **Lifecycle:** Short-lived. They branch off `main` and are merged back via Merge Requests (MRs).
* **Automation Behavior:**
    * **Verification Stage:** Executes lightweight tests (`test-developer`) and fast security scans (`sca-trivy`, `sast-semgrep`).
    * **Policy:** Uses `.security_feature_policy` (non-blocking gates) to allow rapid developer iteration.

### 2. Main / Develop Branches
* **Purpose:** The stable core of the application. 
* **Lifecycle:** Protected branches. No direct pushes allowed.
* **Automation Behavior:**
    * **Strict Verification:** Executes full suite including `test-strict`.
    * **Policy:** Uses `.security_strict_policy` (Hard Gates) to ensure no vulnerabilities or low-quality code are merged.

---

## 🏷️ Release Automation via Git Tags (`vX.Y.Z`)

In an enterprise environment, production builds must be **immutable**. We decouple development from releases using semantic Git Tags (e.g., `v1.1.7`).

### The Release Flow
When a tag is pushed, the pipeline shifts from "Snapshot" mode to "Release" mode:

1.  **Immutability:** The pipeline stops using `-SNAPSHOT` versions and packages the code into an immutable Docker image.
2.  **Registry Push:** The image is pushed to the production repository in **Sonatype Nexus**.
3.  **Deployment Readiness:** The artifact is cryptographically signed (or tracked via SBOM) and ready for GitOps pull-based deployment by ArgoCD.

```text
🌿 FEATURE FLOW (feature/*)
 [Developer Push] ───► Verification (Fast Feedback) ───► Centralize Metrics (DefectDojo)
                                                                 │
                                                       (Create Merge Request)
                                                                 ▼
 🛡️ MAIN FLOW (main)
 [MR Approved] ────► Hard Gate (test-strict) ───► YES (Vulnerabilities?) ───► [Abort Pipeline] ───► Log to DefectDojo
                            │
                            └───► NO (Clean Code) ───► Build -SNAPSHOT ───► Upload to Nexus Snapshots
                                                                                  │
                                                                       (Create Release Git Tag)
                                                                                  ▼
 🏷️ TAG FLOW (v*)
 [Git Tag vX.Y.Z] ──► Build Production Binary (.jar) ──► Upload to Nexus Releases (Immutable)
                                  │
                           (Pack to Local)
                                  ▼
                           [Kaniko Engine] ──► Push Docker Image ──► [Nexus Registry] ──► [ArgoCD Sync] ──► [Minikube]

```