#!/bin/sh

set -e

echo "========================================================================="
echo " DEFECTDOJO INGESTION ENGINE"
echo "========================================================================="

echo "Creating dynamic pipeline Engagement..."

TARGET_START=$(date +%Y-%m-%d)
TARGET_END=$(date +%Y-%m-%d)

RESPONSE=$(curl -s -X POST "$DD_URL/api/v2/engagements/" \
  -H "Authorization: Token $DD_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"name\": \"GitLab Pipeline ${CI_PIPELINE_ID}\",
    \"product\": $DD_PRODUCT_ID,
    \"status\": \"In Progress\",
    \"engagement_type\": \"CI/CD\",
    \"target_start\": \"$TARGET_START\",
    \"target_end\": \"$TARGET_END\",
    \"deduplication_on_engagement\": true
  }")

ENGAGEMENT_ID=$(echo "$RESPONSE" | jq -r '.id')

if [ -z "$ENGAGEMENT_ID" ] || [ "$ENGAGEMENT_ID" = "null" ]; then
  echo "ERROR: Unable to create DefectDojo Engagement. API Response:"
  echo "$RESPONSE"
  exit 1
fi

echo "Engagement successfully initialized with ID: $ENGAGEMENT_ID"

# =========================================================================
# TRIVY SCA ARTIFACT INGESTION
# =========================================================================
echo "Processing Trivy SCA reports..."
if [ -f "trivy-report.sarif" ]; then
  curl -s -X POST "$DD_URL/api/v2/import-scan/" \
    -H "Authorization: Token $DD_TOKEN" \
    -F "scan_type=SARIF" \
    -F "file=@trivy-report.sarif" \
    -F "engagement=$ENGAGEMENT_ID" \
    -F "active=true" \
    -F "verified=false"
  echo "Trivy SARIF upload completed successfully."
else
  echo "WARNING: trivy-report.sarif not found."
fi

# =========================================================================
# SEMGREP SAST ARTIFACT INGESTION
# =========================================================================
echo "Processing Semgrep SAST reports..."
if [ -f "semgrep-report.json" ]; then
  curl -s -X POST "$DD_URL/api/v2/import-scan/" \
    -H "Authorization: Token $DD_TOKEN" \
    -F "scan_type=Semgrep JSON Report" \
    -F "file=@semgrep-report.json" \
    -F "engagement=$ENGAGEMENT_ID" \
    -F "active=true" \
    -F "verified=false"
  echo "Semgrep JSON upload completed successfully."
else
  echo "WARNING: semgrep-report.json not found."
fi

# =========================================================================
# GITLEAKS SECRET ARTIFACT INGESTION
# =========================================================================
echo "Processing Gitleaks Secret reports..."
if [ -f "gitleaks-report.json" ]; then
  curl -s -X POST "$DD_URL/api/v2/import-scan/" \
    -H "Authorization: Token $DD_TOKEN" \
    -F "scan_type=Gitleaks Scan" \
    -F "file=@gitleaks-report.json" \
    -F "engagement=$ENGAGEMENT_ID" \
    -F "active=true" \
    -F "verified=false"
  echo "Gitleaks JSON upload completed successfully."
else
  echo "WARNING: gitleaks-report.json not found."
fi

# =========================================================================
# TRIVY SBOM ARTIFACT INGESTION
# =========================================================================
echo "Processing Trivy SBOM reports..."
if [ -f "sbom-report.json" ]; then
  curl -s -X POST "$DD_URL/api/v2/import-scan/" \
    -H "Authorization: Token $DD_TOKEN" \
    -F "scan_type=CycloneDX Scan" \
    -F "file=@sbom-report.json" \
    -F "engagement=$ENGAGEMENT_ID" \
    -F "active=true" \
    -F "verified=false"
  echo "CycloneDX SBOM upload completed successfully."
else
  echo "WARNING: sbom-report.json not found."
fi

echo "========================================================================="
echo " DefectDojo integration cycle completed successfully."
echo "========================================================================="