#!/usr/bin/env bash
set -euo pipefail

# ---- Required values (from the Lovable BigQuery connector) ----
# Prompted interactively if not already set as environment variables.
GCP_PROJECT="${GCP_PROJECT:-}"
WORKSPACE_ID="${WORKSPACE_ID:-}"

if [[ -z "${GCP_PROJECT}" ]]; then
  read -rp "GCP project ID: " GCP_PROJECT
fi
if [[ -z "${WORKSPACE_ID}" ]]; then
  read -rp "Lovable workspace ID: " WORKSPACE_ID
fi

if [[ -z "${GCP_PROJECT}" || -z "${WORKSPACE_ID}" ]]; then
  echo "Error: both GCP project ID and Lovable workspace ID are required." >&2
  exit 1
fi

# ---- Defaults ----
POOL_ID="lovable-dev"
PROVIDER_ID="lovable-gateway"
SA_NAME="lovable-bigquery"
LOCATION="global"
GATEWAY_SA_EMAIL="connector-gateway@lovable-core-prod.iam.gserviceaccount.com"


# ---- Derived ----
SA_EMAIL="${SA_NAME}@${GCP_PROJECT}.iam.gserviceaccount.com"
SUBJECT_TOKEN_AUDIENCE="https://connector-gateway.lovable.dev/workspaces/${WORKSPACE_ID}"

gcloud config set project "${GCP_PROJECT}"
PROJECT_NUMBER=$(gcloud projects describe "${GCP_PROJECT}" --format="value(projectNumber)")

POOL_RESOURCE="projects/${PROJECT_NUMBER}/locations/${LOCATION}/workloadIdentityPools/${POOL_ID}"

# Enable APIs
gcloud services enable \
  iam.googleapis.com sts.googleapis.com \
  iamcredentials.googleapis.com bigquery.googleapis.com

# Create WIF pool (idempotent)
if ! gcloud iam workload-identity-pools describe "${POOL_ID}" \
    --location="${LOCATION}" --format="value(name)" &>/dev/null; then
  gcloud iam workload-identity-pools create "${POOL_ID}" \
    --location="${LOCATION}" \
    --display-name="Lovable WIF Pool"
fi

# Create OIDC provider (idempotent)
if ! gcloud iam workload-identity-pools providers describe "${PROVIDER_ID}" \
    --location="${LOCATION}" \
    --workload-identity-pool="${POOL_ID}" --format="value(name)" &>/dev/null; then
  gcloud iam workload-identity-pools providers create-oidc "${PROVIDER_ID}" \
    --location="${LOCATION}" \
    --workload-identity-pool="${POOL_ID}" \
    --issuer-uri="https://accounts.google.com" \
    --allowed-audiences="${SUBJECT_TOKEN_AUDIENCE}" \
    --attribute-mapping="google.subject=assertion.sub,attribute.email=assertion.email" \
    --attribute-condition="assertion.email == '${GATEWAY_SA_EMAIL}'"
fi

# Create service account (idempotent)
if ! gcloud iam service-accounts describe "${SA_EMAIL}" &>/dev/null; then
  gcloud iam service-accounts create "${SA_NAME}" \
    --display-name="Lovable BigQuery Reader"
fi

sleep 5

# Grant BigQuery roles
for ROLE in "roles/bigquery.dataViewer" "roles/bigquery.jobUser"; do
  gcloud projects add-iam-policy-binding "${GCP_PROJECT}" \
    --member="serviceAccount:${SA_EMAIL}" \
    --role="${ROLE}" --condition=None --quiet
done

# Allow WIF pool to impersonate the service account
gcloud iam service-accounts add-iam-policy-binding "${SA_EMAIL}" \
  --role="roles/iam.workloadIdentityUser" \
  --member="principalSet://iam.googleapis.com/${POOL_RESOURCE}/*"

# Print values for Lovable
AUDIENCE="//iam.googleapis.com/${POOL_RESOURCE}/providers/${PROVIDER_ID}"

echo ""
echo "=== Paste these into the BigQuery connector in Lovable ==="
echo ""
echo "  WIF Audience:          ${AUDIENCE}"
echo "  Service Account Email: ${SA_EMAIL}"
echo ""
echo "NOTE: IAM bindings can take up to 5 minutes to propagate."
