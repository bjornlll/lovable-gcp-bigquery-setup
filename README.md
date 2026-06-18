# Lovable BigQuery GCP Setup

[`provision.sh`](./provision.sh) provisions everything Lovable needs to read your BigQuery data via [Workload Identity Federation](https://cloud.google.com/iam/docs/workload-identity-federation) — no service account keys. When it finishes it prints a **WIF Audience** and **Service Account Email** to paste into the BigQuery connector in Lovable.

## Run it in Google Cloud Shell

[![Open in Cloud Shell](https://gstatic.com/cloudssh/images/open-btn.svg)](https://shell.cloud.google.com/cloudshell/editor?cloudshell_git_repo=https://github.com/bjornlll/lovable-gcp-bigquery-setup.git&cloudshell_print=instructions.txt)

Or open this URL directly:

```
https://shell.cloud.google.com/cloudshell/editor?cloudshell_git_repo=https://github.com/bjornlll/lovable-gcp-bigquery-setup.git&cloudshell_print=instructions.txt
```

Then, in the terminal:

```bash
./provision.sh
```

You'll be prompted for your **GCP project ID** and **Lovable workspace ID** (both from the BigQuery connector in Lovable). Copy the printed **WIF Audience** and **Service Account Email** back into that connector.

> **Note:** IAM bindings can take up to 5 minutes to propagate. If the connector fails to authenticate immediately, wait a few minutes and retry.

## Requirements

- A Google Cloud project with billing enabled
- Permission to manage IAM, service accounts, and enable APIs (e.g. `roles/owner`)

The script enables the required APIs automatically and is idempotent — safe to re-run.
