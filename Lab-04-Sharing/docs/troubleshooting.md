# 🔍 Troubleshooting Guide — S3 Lab 04

## Step 1 — Confirm the Symptom

```bash
curl -I "$(terraform output -raw presigned_url)"
# HTTP/1.1 403 Forbidden
# <Error><Code>AccessDenied</Code>
#   <Message>Request has expired</Message></Error>
```

That specific error message — **"Request has expired"** — is the key
diagnostic clue. This is different from a plain `AccessDenied` caused by
missing permissions.

---

## Step 2 — Inspect the Presigned URL Itself

Presigned URLs embed their expiry parameters directly in the query string:

```bash
terraform output -raw presigned_url
# https://bucket.s3.region.amazonaws.com/index.html
#   ?X-Amz-Algorithm=AWS4-HMAC-SHA256
#   &X-Amz-Credential=...
#   &X-Amz-Date=20260101T120000Z
#   &X-Amz-Expires=5          ← THIS is the problem
#   &X-Amz-SignedHeaders=host
#   &X-Amz-Signature=...
```

`X-Amz-Expires=5` confirms the URL was only ever valid for 5 seconds from
the moment it was generated (`X-Amz-Date`).

---

## Step 3 — Confirm the Bucket Itself Is Fine

```bash
# Public Access Block is fully on — intentional, not the bug
aws s3api get-public-access-block --bucket $(terraform output -raw bucket_name)

# The object exists and is retrievable with proper credentials
aws s3 ls s3://$(terraform output -raw bucket_name)/
```

This confirms the bucket configuration itself is correct — the problem is
purely the expiry window on the shared URL.

---

## Fix Options

**Option A — Deploy the fixed Terraform config:**
```bash
cd ../fixed && terraform init && terraform apply
```

**Option B — Generate a new presigned URL manually with a longer expiry:**
```bash
aws s3 presign "s3://$(terraform output -raw bucket_name)/index.html" \
  --expires-in 3600
```

---

## Quick Verify After Fix

```bash
curl -I "$(terraform output -raw presigned_url)"
# HTTP/1.1 200 OK
```
