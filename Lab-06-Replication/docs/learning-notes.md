# 📚 Learning Notes — S3 Replication

## Requirements for S3 Replication to Work at All

| Requirement | Purpose |
|---|---|
| Versioning enabled on BOTH buckets | Replication is version-based, not just "current object" |
| IAM role with correct permissions | The S3 service itself performs replication using this role |
| Replication configuration on the SOURCE bucket | Defines what gets replicated and where |
| Rule status = `Enabled` | A `Disabled` rule exists but does nothing |
| **Object matches the rule's filter** | The part this lab focuses on |

All five must be true. This lab's other four requirements were already
correct — only the filter/object-key relationship was wrong.

---

## Replication Filters Are Prefix (or Tag) Scoped, Not "Everything"

```hcl
filter {
  prefix = "archive/"
}
```

This means: **only** objects whose key starts with `archive/` are
eligible for replication under this rule. An object like `index.html`,
`logs/2026-01-01.txt`, or `archived-report.pdf` (note: does NOT start
with `archive/`, just contains similar text) will never match.

To replicate everything, use an empty filter:

```hcl
filter {
  prefix = ""   # matches all objects
}
```

Or omit the `filter` block/`Filter` in favour of the older
`prefix`-at-rule-level syntax where supported — behaviourally similar
but check current provider documentation, as replication configuration
syntax has evolved across S3 API versions.

---

## Why Replication Failures Are Hard to Notice

Unlike many AWS misconfigurations, a filter mismatch produces **no error,
no failed-replication metric, no CloudTrail event indicating a problem**.
The object was never eligible for replication in the first place, so
from S3's perspective, nothing went wrong — it simply did exactly what
it was configured to do.

**Detection strategy:** Regularly compare object counts/prefixes between
source and destination, or use S3 Replication Time Control (RTC) with
CloudWatch metrics (`OperationsPendingReplication`,
`BytesPendingReplication`) to monitor replication health proactively
rather than discovering gaps by manual inspection.

---

## S3 Labs Series — Complete (All 6 Labs)

| Lab | Bug |
|---|---|
| Lab 01 | Public policy re-blocked and deleted post-deploy |
| Lab 02 | Bucket accessed via a URL built for the wrong region |
| Lab 03 | Bad content overwrote good content — recovered via versioning |
| Lab 04 | Presigned URL expired before it could be used |
| Lab 05 | Explicit Deny statement cancelled a public Allow |
| **Lab 06** | **Object uploaded outside the replication filter prefix** |
