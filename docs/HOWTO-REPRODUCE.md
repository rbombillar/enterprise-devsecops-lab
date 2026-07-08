# How to Reproduce

This guide outlines the environment requirements, variable configuration, and test scenarios to replicate this DevSecOps lab.

## 1. Prerequisites (Service Stack)
To fully replicate this environment, ensure the following services are accessible:
* **GitLab CI/CD:** Orchestration engine.
* **Minikube:** Local Kubernetes cluster for application deployment.
* **ArgoCD:** GitOps controller for automated synchronization and deployment.
* **Sonatype Nexus:** 
    * **Port 8081:** Web UI for administration and repository management.
    * **Port 8082:** Registry port for Docker images and artifact distribution.
* **SonarQube:** Quality Gate enforcement.
* **DefectDojo:** Vulnerability management dashboard.

## 2. Configuration (GitLab Variables)
Configure the following variables in your GitLab CI/CD settings:

| Variable Name | Type | Description |
| :--- | :--- | :--- |
| `DD_PRODUCT_ID` | Variable | ID of the project in DefectDojo. |
| `DD_TOKEN` | Variable | Auth token for DefectDojo. |
| `DD_URL` | Variable | DefectDojo base URL. |
| `MAVEN_SETTINGS` | **File** | Maven `settings.xml` (see note below). |
| `NEXUS_REGISTRY_PASSWORD` | Variable | Password or deployment token for private Nexus registry authentication. |
| `NEXUS_REGISTRY_URL` | Variable | Private registry URL. |
| `NEXUS_REGISTRY_USER` | Variable | Username for private Nexus registry authentication. |
| `SONAR_HOST_URL` | Variable | SonarQube server URL. |
| `SONAR_TOKEN` | Variable | Token for SonarQube authentication. |

> ⚠️ **Important Security Note on Authentication Tokens:**
> *   **`SONAR_TOKEN`**: Must be generated from your SonarQube instance under **User > My Account > Security > Tokens**. Choose a *Project* or *User* token type.
> *   **`DD_TOKEN`**: Retrieve this from your DefectDojo dashboard by navigating to your user profile in the top right corner and selecting **API v2 Key**.
> * **`NEXUS_REGISTRY_PASSWORD`**: Use your dedicated deployment user credentials or temporary access token configured in Nexus.
>
>
> All tokens and URLs listed above must be populated within GitLab under **Settings > CI/CD > Variables**. Ensure that both tokens are configured as **Masked** to prevent exposure within the pipeline execution logs.

> **Note on `MAVEN_SETTINGS`:** Configure as a `File` type in GitLab with the following content. 
> This configuration uses environment variables to ensure credentials remain secure and are not hardcoded in the repository:
>
> ```xml
> <settings xmlns="[http://maven.apache.org/SETTINGS/1.0.0](http://maven.apache.org/SETTINGS/1.0.0)" 
>           xmlns:xsi="[http://www.w3.org/2001/XMLSchema-instance](http://www.w3.org/2001/XMLSchema-instance)" 
>           xsi:schemaLocation="[http://maven.apache.org/SETTINGS/1.0.0](http://maven.apache.org/SETTINGS/1.0.0) [https://maven.apache.org/xsd/settings-1.0.0.xsd](https://maven.apache.org/xsd/settings-1.0.0.xsd)">
>     <servers>
>         <server>
>             <id>nexus-releases</id>
>             <username>${env.NEXUS_REGISTRY_USER}</username>
>             <password>${env.NEXUS_REGISTRY_PASSWORD}</password>
>         </server>
>         <server>
>             <id>nexus-snapshots</id>
>             <username>${env.NEXUS_REGISTRY_USER}</username>
>             <password>${env.NEXUS_REGISTRY_PASSWORD}</password>
>         </server>
>     </servers>
> </settings>
> ```

---

## 3. Validation Cases

### CASE 1: Full Lifecycle (Happy Path)
Demonstrates a successful end-to-end integration of a new feature.

![Full_lifecycle](docs/assets/full_lifecycle_feature_branch.png)

* **Verification:** Check DefectDojo for the generated security report and the pipeline status in GitLab.

* **Engagements**

![Engagements](docs/assets/engagements.png)

* **Trivy Scan**

![Trivy_Scan](docs/assets/trivy_scan_dojo.png)

* **Semgrep Scan**

![Semgrep_Scan](docs/assets/semgrep_scan_dojo.png)

* **Gitleak Scan**

![Gitleak_Scan](docs/assets/gitleak_scan_dojo.png)

* **CycloneDX Scan**

![CycloneDX_Scan](docs/assets/cycloneDX_scan_dojo.png)


* **Action:** Merge a clean feature branch into `main`.

![merge_branch_to_main](docs/assets/merge_branch_to_main_failed.png)

> ⚠️ **Note on Pipeline Behavior (Decoupled Telemetry Ingestion):**
> As shown in the screenshot above, when `test-strict` fails due to quality or code policy violations, the pipeline correctly enters an **Abort State** to block any downstream deployment or release tasks. 
> 
> However, the `defectdojo` job in the `upload` stage executes successfully because its Directed Acyclic Graph (DAG) dependencies—explicitly declared via the `needs` property—are strictly bound to the security scanning jobs (`sca-trivy`, `sast-semgrep`, etc.). Since all security tools completed their execution successfully, the vulnerability metrics are seamlessly synchronized to DefectDojo. This architectural decoupling ensures that a failure in application unit or code quality testing never leaves the engineering team blind, maintaining immediate security telemetry.

* **Expected Outcome:** All pipeline stages on the feature branch (`build`, `test`, `security`, `sbom`) pass successfully. After integration, the main pipeline triggers a **Hard Gate failure** at the `test-strict` stage, blocking the release but successfully logging the security metrics to DefectDojo.


## 🟢 Case 2: Successful Main Pipeline Verification & Snapshot Release

### **Objective**
Demonstrate the behavior of the enterprise gatekeeper when all quality and security checks pass successfully on the `main` branch, triggering the automatic generation and registry upload of a development snapshot.

### **How to Reproduce & Setup**
1. **Apply the Verification Bypass:** To simulate a clean, compliant build without modifying the underlying codebase, append the execution bypass (`|| true`) to the strict test script within `test.yml`:

![bypass_test_strict](docs/assets/bypass_test_strict.png)

### Execution Results

![merge_to_main_success](docs/assets/merge_to_main_success.png)

* **Snapshot Delivery:** Confirm the deployment of the artifact in the Nexus `maven-snapshots` repository.

![maven_snapshots](docs/assets/maven_snapshots.png)

> **Note:** The `test-strict` stage acts as the primary quality barrier. Upon successful execution of this stage and subsequent security scans, the pipeline promotes the build to a `SNAPSHOT` artifact. This ensures that only code meeting our defined quality standards is integrated into the `main` branch.


### CASE 3: Release Tagging (Production Workflow)
Demonstrates the automated promotion of code to a "Release" status using Git tags.

*   **Action:** Create and push a new tag to the repository (e.g., `git tag v1.0.0 && git push origin v1.0.0`).
*   **Expected Outcome:** The pipeline identifies the tag and triggers a dedicated "Release" job, promoting the validated artifact from the `snapshots` repository to the immutable `releases` repository in Nexus.
*   **Verification:** 
    *   **Pipeline Execution:** The pipeline successfully completes the release stages, including `publish-nexus` for the JAR artifact and `publish-docker` for the container image.
        ![job_tags](docs/assets/jobs_tag.png)
    *   **Repository Promotion:** We verify that the `webgoat` application artifact has been successfully deployed to the `maven-releases` repository in Sonatype Nexus, confirming it is ready for production.
    
        ![maven_releases](docs/assets/maven_releases.png)
    
    * **GitOps Synchronization (ArgoCD):** We verify that ArgoCD automatically detects the new production-ready image tag specified by the GitOps repository manifests, triggering a successful reconciliation. The application transition achieves a fully synchronized and healthy deployment tree.
        ![argocd_success](docs/assets/argocd.png)

> **Note on Workflow:** By leveraging Git tags, we ensure that only audited and tested code is promoted. The pipeline logic is configured to differentiate between standard merge requests (which produce ephemeral snapshots) and tagged releases (which produce immutable versions), strictly adhering to infrastructure-as-code and release management principles.

> **Technical Insight (CI/CD Tag Logic):**
> When a Git tag is pushed, the pipeline behaves differently than during a standard merge request. By utilizing `rules` in our `.gitlab-ci.yml`, we configure the pipeline to specifically look for the presence of a tag. 
>
> In this workflow, the pipeline identifies the new tag event and prioritizes the "Release" jobs, effectively bypassing or skipping the standard integration stages that are only required for feature branches. This ensures that the production-ready artifact is built exclusively from the latest tagged commit, maintaining absolute version integrity and preventing redundant executions.

### CASE 4: Tagging on Feature Branches (Branch Protection Workflow)
Demonstrates the pipeline's security boundary, ensuring that only tags pushed to the `main` branch trigger an official production release.

* **Action:** Create and push a Git tag from a development or feature branch instead of main (e.g., while working on `feature/pipeline-context`, run `git tag v1.1.0-beta && git push origin v1.1.0-beta`).
* **Expected Outcome:** The pipeline identifies that the tag event did not originate from the protected `main` branch. It automatically restricts the execution to a isolated `debug` status, successfully bypassing the formal release and artifact publication stages to prevent polluting the immutable Nexus repositories.
* **Verification:** 
* **Feature Branch Tagging:** We verify that the tag was explicitly pushed on top of a non-main branch context.
        ![feature_branch_tag](docs/assets/git_tag_on_feature_branch.png)
    * **Debug-Only Execution:** The pipeline runs successfully in green, but the logs and stage visibility confirm that it only executed the safe verification/debug jobs, skipping `publish-nexus` and `publish-docker`.
        ![debug_job_only](docs/assets/debug_job_only.png)

> **Note on Safety:** This behavior enforces strict repository hygiene. In a real-world enterprise environment, allowing arbitrary branches to publish tagged artifacts can lead to untrusted or untested images overwrite version control. This rule safeguards the integrity of the `releases` repository.

## ☸️ Continuous Deployment via ArgoCD & Kubernetes (Minikube Setup)

Once the immutable Docker image or binary is verified and hosted within the **Nexus Repository Manager**, the deployment stage relies on **ArgoCD** using a pull-based GitOps model to sync the desired state into a local **Minikube** cluster.

### 🔐 Nexus Authentication & Kubernetes Secrets Setup

To allow Kubernetes pods and ArgoCD components to safely pull artifacts or images from a secure, authenticated enterprise Nexus instance without exposing raw credentials, we implement **Kubernetes Secrets** directly inside the target namespace.

Before deploying, the following credentials must be generated in the Minikube environment:

#### 1. Image Pull Secret (For Docker Images in Nexus Registry)
To allow the Kubernetes nodes to pull the application image from your private Nexus registry, execute:

```bash
kubectl create secret docker-registry nexus-credentials \
  --docker-server=http://$NEXUS_REGISTRY_URL:8082 \
  --docker-username="<your-nexus-username>" \
  --docker-password="<your-nexus-password>" \
  --namespace=webgoat
```
**deployment.yaml**

![deployment](docs/assets/deployment.png)

**service.yaml**

![service](docs/assets/service.png)