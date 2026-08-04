# 📚 Learning Notes — S3 Versioning & Recovery

## How Versioning Changes "Overwrite" Behaviour

Without versioning, uploading to an existing key **destroys** the previous
object permanently. With versioning enabled, every `PutObject` to the same
key creates a **new version** — nothing is destroyed, only superseded.

```
Without versioning:
  PUT index.html (v1: good) → object is "good"
  PUT index.html (v2: bad)  → "good" is GONE, object is "bad"

With versioning enabled:
  PUT index.html (v1: good) → v1 exists, IsLatest=true
  PUT index.html (v2: bad)  → v2 exists, IsLatest=true; v1 still exists, IsLatest=false
```

## Recovering Deleted Objects (Bonus Concept)

Versioning also protects against deletion. A `DeleteObject` call without a
`VersionId` doesn't erase anything — it adds a **delete marker** as the new
current version. Removing the delete marker restores the object:

```bash
# Find and remove the delete marker to "undelete" an object
aws s3api list-object-versions --bucket <bucket> --prefix <key> \
  --query "DeleteMarkers[?IsLatest==\`true\`].VersionId" --output text

aws s3api delete-object --bucket <bucket> --key <key> --version-id <delete-marker-id>
```

## Cost Consideration

Every version of every object is billed as separate storage. Use S3
Lifecycle rules to transition or expire non-current versions after a
reasonable retention period, so recovery capability doesn't turn into
unbounded storage growth.

## S3 Labs Series (So Far)

| Lab | Topic |
|---|---|
| Lab 01 | Public policy re-blocked and deleted post-deploy |
| Lab 02 | Bucket accessed via a URL built for the wrong region |
| **Lab 03** | **Bad content overwrote good content — recovered via versioning** |
| Lab 04 | Sharing *(next)* |
| Lab 05 | Permissions *(next)* |
| Lab 06 | Replication *(next)* |
