# Lovable BigQuery GCP Setup

This repo contains [`provision.sh`](./provision.sh), a script that provisions everything Lovable needs to connect to your BigQuery data using [Workload Identity Federation](https://cloud.google.com/iam/docs/workload-identity-federation) (no service account keys required).

It creates:

- A Workload Identity Pool and an OIDC provider locked to the Lovable connector gateway
- A `lovable-bigquery` service account with `bigquery.dataViewer` and `bigquery.jobUser` roles
- An IAM binding that lets the federated identity impersonate that service account

When it finishes, it prints the **WIF Audience** and **Service Account Email** to paste into the BigQuery connector in Lovable.

## Run it in Google Cloud Shell

[![Open in Cloud Shell](https://gstatic.com/cloudssh/images/open-btn.svg)](https://shell.cloud.google.com/cloudshell/editor?cloudshell_git_repo=https://github.com/bjornlll/lovable-gcp-bigquery-setup.git&cloudshell_open_in_editor=provision.sh)

Or open this URL directly:

```
https://shell.cloud.google.com/cloudshell/editor?cloudshell_git_repo=https://github.com/bjornlll/lovable-gcp-bigquery-setup.git&cloudshell_open_in_editor=provision.sh
```

This clones the repo into your Cloud Shell environment and opens `provision.sh` in the editor.

### Steps

1. Click the **Open in Cloud Shell** button above (or paste the URL). Approve the prompt to clone the repo.
2. In the Cloud Shell editor, open `provision.sh` and fill in the two required values at the top:
   - `GCP_PROJECT` — your Google Cloud project ID
   - `WORKSPACE_ID` — your Lovable workspace ID
3. In the Cloud Shell terminal, run:

   ```bash
   cd lovable-gcp-bigquery-setup
   ./provision.sh
   ```

4. When prompted, authorize Cloud Shell to use your credentials.
5. Copy the **WIF Audience** and **Service Account Email** from the output and paste them into the BigQuery connector in Lovable.

> **Note:** IAM bindings can take up to 5 minutes to propagate. If the connector fails to authenticate immediately, wait a few minutes and retry.

## Requirements

- A Google Cloud project with billing enabled
- Permission to manage IAM, service accounts, and enable APIs in that project (e.g. `roles/owner` or equivalent)

The script enables the required APIs (`iam`, `sts`, `iamcredentials`, `bigquery`) automatically and is idempotent — safe to re-run.
