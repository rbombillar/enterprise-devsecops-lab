# Security Scanning & Vulnerability Orchestration

This document defines the Static Application Security Testing (SAST) methodology and the centralized vulnerability management engine integrated into the pipeline.

## 🛡️ Static Application Security Testing (SAST) via Semgrep

Security is shifted to the earliest possible stage of development (Shift-Left) by executing containerized **Semgrep** scans during the `Test & Scan` stage. 

### Key Capabilities:
* **Custom Rule Blueprints:** Scans the codebase against rulesets tailored for Java, mapping findings to OWASP Top 10 vulnerabilities, hardcoded secrets, and critical security misconfigurations.
* **Failing the Security Gate:** If a scan detects vulnerabilities categorized as `HIGH` or `CRITICAL`, the pipeline triggers an immediate exit code, aborting downstream build and deployment stages to maintain the integrity of our artifact chain.
* **Noise Reduction:** Our policy focuses on high-confidence findings to prevent developer burnout and ensure that every security incident reported is meaningful and actionable.

---

## 🏎️ Vulnerability Orchestration with DefectDojo

To prevent security findings from becoming "ignored" PDFs or unreadable CI log text, we automate the ingestion process into **DefectDojo**, our enterprise-grade vulnerability management platform.

### The Ingestion Workflow
Once a scan is completed, the resulting JSON report is parsed and pushed directly into our vulnerability dashboard.

```text
 [Semgrep Scan] ──> Generates semgrep.json ──> [GitLab Runner API Script] ──(POST)──> [DefectDojo Engine]