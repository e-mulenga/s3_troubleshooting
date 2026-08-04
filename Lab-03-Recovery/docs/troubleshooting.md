# 🔍 Troubleshooting Guide — S3 Lab 03

## Step 1 — Confirm the Symptom

```bash
curl $(terraform output -raw bucket_url)
# Shows "Coming Soon" instead of the expected page
```

## Step 2 — Check if Versioning Is Enabled

```bash
aws s3api get-bucket-versioning --bucket $(terraform output -raw bucket_name)
# { "Status": "Enabled" }
```

Good news — if versioning is enabled, previous content may still exist.

## Step 3 — List All Versions of the Object

```bash
aws s3api list-object-versions \
  --bucket $(terraform output -raw bucket_name) \
  --prefix index.html \
  --query "Versions[].{VersionId:VersionId,IsLatest:IsLatest,LastModified:LastModified,Size:Size}"

# Output shows TWO versions:
# [
#   { "VersionId": "v2xyz...", "IsLatest": true,  "Size": 320 }  ← current: BAD content
#   { "VersionId": "v1abc...", "IsLatest": false, "Size": 512 }  ← previous: GOOD content
# ]
```

## Step 4 — Inspect the Older Version to Confirm It's Correct

```bash
aws s3api get-object \
  --bucket $(terraform output -raw bucket_name) \
  --key index.html \
  --version-id <OLDER_VERSION_ID> \
  /tmp/check.html

cat /tmp/check.html
# Confirms this is the correct page
```

## Step 5 — Restore the Correct Version

```bash
BUCKET=$(terraform output -raw bucket_name)

aws s3api copy-object \
  --bucket $BUCKET \
  --copy-source "$BUCKET/index.html?versionId=<OLDER_VERSION_ID>" \
  --key index.html
```

This creates a **new** version with the old (correct) content as the
new current version — the object history is preserved, nothing is lost.

## Verify

```bash
curl $(terraform output -raw bucket_url)
# Shows the correct content
```
