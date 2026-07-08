# Vulnerability Management: DefectDojo Integration

This document details how security findings are ingested, deduplicated, and managed within our centralized vulnerability platform.

## 🎯 The Vision
Automated security scanning is ineffective if findings remain trapped in CI logs. We integrate **DefectDojo** to transform raw scan data into an actionable roadmap for security remediation.

## ⚙️ The Integration Pipeline
The pipeline parses tool-specific reports (e.g., Semgrep JSON) and utilizes the DefectDojo API to synchronize findings.

### Pipeline-to-Dojo Flow
1. **Report Generation:** Security tools generate standardized JSON reports during the `Test & Scan` stage.
2. **Orchestration:** A dedicated GitLab CI script (using `curl` or a Python helper) triggers the DefectDojo API.
3. **Ingestion & Deduplication:** DefectDojo maps findings to the specific application project, automatically merging duplicates from subsequent pipeline runs.

---

## 📈 Management Capabilities
* **Risk Acceptance:** Security teams can mark specific findings as "Accepted Risk" directly in the dashboard, preventing the pipeline from failing on known, low-risk issues.
* **MTTR Tracking:** Visualizes the "Mean Time to Remediate," providing clear metrics on how fast the development team is closing security gaps.
* **Auditability:** Provides a historical record of all identified vulnerabilities for compliance reporting.