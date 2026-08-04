# 🔍 Troubleshooting Guide — S3 Lab 06

## Step 1 — Confirm the Symptom

```bash
aws s3 ls s3://$(terraform output -raw source_bucket_name)/ --recursive
# index.html   <-- object exists in source

aws s3 ls s3://$(terraform output -raw destination_bucket_name)/ --recursive
# (empty)      <-- nothing in destination, even after waiting several minutes
```

## Step 2 — Rule Out the Basics

```bash
# Versioning enabled on both buckets? (hard requirement for replication)
aws s3api get-bucket-versioning --bucket $(terraform output -raw source_bucket_name)
aws s3api get-bucket-versioning --bucket $(terraform output -raw destination_bucket_name)
# Both: { "Status": "Enabled" } — not the problem

# Is the replication rule actually Enabled?
aws s3api get-bucket-replication --bucket $(terraform output -raw source_bucket_name)
```

```json
{
  "ReplicationConfiguration": {
    "Role": "arn:aws:iam::...:role/s3-labs-lab-06-replication-role",
    "Rules": [
      {
        "ID": "ReplicateArchive",
        "Status": "Enabled",
        "Filter": { "Prefix": "archive/" },
        "Destination": { "Bucket": "arn:aws:s3:::...-dst-..." }
      }
    ]
  }
}
```

**This is the clue** — `"Filter": { "Prefix": "archive/" }`. The rule only
replicates objects whose key starts with `archive/`.

## Step 3 — Check the Object's Actual Key

```bash
aws s3api list-objects-v2 --bucket $(terraform output -raw source_bucket_name) \
  --query "Contents[].Key"
# ["index.html"]
```

`index.html` does not start with `archive/` — it does not match the
filter. That's the entire explanation. No error is ever raised for this;
S3 replication just silently skips non-matching objects.

## Fix Options

**Option A — Deploy the fixed Terraform config:**
```bash
cd ../fixed && terraform init && terraform apply
```

**Option B — Re-upload the object under the correct prefix:**
```bash
aws s3 cp s3://$(terraform output -raw source_bucket_name)/index.html \
          s3://$(terraform output -raw source_bucket_name)/archive/index.html
```

**Option C — Change the replication filter to match existing objects:**
```bash
# Remove the filter (or set prefix = "") to replicate everything
```

## Verify

```bash
sleep 30
aws s3 ls s3://$(terraform output -raw destination_bucket_name)/ --recursive
# archive/index.html
```
