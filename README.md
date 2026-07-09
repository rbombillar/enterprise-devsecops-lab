# Enterprise DevSecOps Lab

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

## Overview
This repository showcases an enterprise-grade DevSecOps pipeline designed to secure, package, and deploy a Java-based microservice using **WebGoat** as the target vulnerable application. The project demonstrates an end-to-end automated **Software Development Lifecycle (SDLC)** focusing on "Shift-Left" security and declarative GitOps principles.

## Architecture
This project implements an isolated network architecture where CI, artifact storage, and orchestration collaborate securely.

![Pipeline Architecture Diagram](docs/assets/architecture.png)

For a deep technical breakdown of the infrastructure layers, end-to-end data flows, network matrices, and security isolations, please refer to the full documentation:

👉 **[Read the System Architecture Specification](docs/architecture.md)**

## Documentation Index
To maintain clean documentation, detailed workflows and technical specifications are modularized:

* **[01. Git Workflow & Branching Strategy](./docs/01-git-workflow.md)**: Standardized flow for feature development and release tagging.
* **[02. CI/CD Pipeline Definition](./docs/02-ci-pipeline.md)**: Stages and execution logic breakdown.
* **[03. Quality Gates & Standards](./docs/03-quality-gates.md)**: Compliance requirements for Maven and code standards.
* **[04. Security Strategy & SAST](./docs/04-security-scanning.md)**: Vulnerability scanning and "Shift-Left" enforcement.
* **[05. Docker Containerization](./docs/05-container-security.md)**: Multi-stage build process and technical optimizations.
* **[06. Vulnerability Management](./docs/06-runtime-security.md)**: Centralized reporting and tracking via DefectDojo.

## Getting Started
For local environment setup, configuration of secrets, and pipeline execution, refer to our [Installation & Reproduction Guide](./docs/HOWTO-REPRODUCE.md).

---

## Project Structure
```text
├── .gitlab-ci.yml             # Main GitLab CI pipeline orchestrator
├── ci/
│   ├── jobs/                  # Modularized job definitions
│       ├── test.yml
│       └── release.yml
│   └── templates/             # Reusable pipeline templates
│       ├── flow.yml
│       └── maven.yml
├── docs/                      # Technical documentation index
├── Dockerfile                 # Optimized multi-stage container definition
├── pom.xml                    # Maven project configuration
└── README.md                  # Main entry point
```

### 🚀 Future Improvements & Roadmap
To further enhance the security, observability, and automation of this lab, the following improvements are planned:

* **Secrets Management with HashiCorp Vault:** Integrate Vault to dynamically inject secrets (credentials, API tokens) into the pipeline, replacing hardcoded variables and enhancing the "least privilege" principle.
* **Observability Stack (Prometheus, Grafana, Loki):** Implement a monitoring and logging layer to visualize pipeline metrics, resource utilization, and application logs in real-time.
* **Infrastructure as Code (IaC) - Terraform:** Move from manual infrastructure configurations to declarative IaC to ensure environment reproducibility.
* **Automated Notifications:** Integrate Slack or Microsoft Teams webhooks to receive real-time alerts on pipeline failures, security vulnerabilities, or successful deployments.
* **Cloud-Native Migration (GitHub Actions):** Explore porting the workflow to GitHub Actions to evaluate portability across platforms and compare CI/CD features with GitLab CI.
* **Dynamic Application Security Testing (DAST):** Integrate tools like OWASP ZAP to test the application for runtime vulnerabilities during the deployment phase.
* **Ephemeral Preview Environments:** Implement an automated workflow that provisions isolated, short-lived environments for every Merge Request. This allows stakeholders to review new features in a production-like staging environment before merging, effectively eliminating "it works on my machine" issues and accelerating the feedback loop.

---

## 🤵‍♂️ Author & Core Architect

This framework and architecture were designed, built, and validated from scratch to demonstrate production-ready DevSecOps pipeline patterns.

**Rodrigo Bombillar**
* 💼 **LinkedIn:** [linkedin.com/in/rodrigo-bombillar-089ba6316](https://www.linkedin.com/in/rodrigo-bombillar-089ba6316)
* 🛠️ **GitHub:** [@rbombillar](https://github.com/rbombillar)
* 📧 **Contact:** rodrigobombillar@gmail.com

---