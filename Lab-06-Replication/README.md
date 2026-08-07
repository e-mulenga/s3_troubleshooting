# 🔍 S3 Lab 06: Replication

[![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](https://terraform.io)
[![AWS](https://img.shields.io/badge/AWS-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white)](https://aws.amazon.com)
[![Level](https://img.shields.io/badge/Level-Associate-blue?style=for-the-badge)]()
[![Difficulty](https://img.shields.io/badge/Difficulty-Intermediate-orange?style=for-the-badge)]()

> A replication rule is configured between two buckets — versioning is
> enabled on both, the replication role has the right permissions, the
> rule status is Enabled — but objects uploaded to the source bucket
> never appear in the destination. Your mission: find why replication
> silently does nothing.
>
---

## 🧭 S3 Lab Series

| Lab | Topic |
|---|---|
| Lab 01 | Access — public policy silently re-blocked post-deploy |
| Lab 02 | Bucket Region — endpoint built for the wrong region |
| Lab 03 | Recovery — wrong content deployed, correct version still exists |
| Lab 04 | Sharing — presigned URL expires before it can be used |
| Lab 05 | Permissions — explicit Deny overrides a public Allow |
| **Lab 06** | Replication — object never matches the replication filter | ⬅️ **You are here** |

---

## 🎯 Lab Objective

Source and destination buckets both have versioning enabled (a hard
requirement for replication). The replication role has exactly the
permissions it needs. The rule is `Enabled`. Everything *should* work.

An object (`index.html`) is uploaded to the source bucket — but it never
shows up in the destination bucket, no matter how long you wait.

**Your task:** Find why this specific object is never replicated.

---

## 🐛 The Bug

<details>
<summary>⚠️ Click to reveal the bug (try to find it yourself first!)</summary>

### Root Cause

**The replication rule is scoped to a prefix filter (`archive/`), but the
object is uploaded to the bucket root — it never matches the filter.**

```hcl
# Replication rule — only replicates objects under archive/
resource "aws_s3_bucket_replication_configuration" "lab" {
  role   = aws_iam_role.replication.arn
  bucket = aws_s3_bucket.source.id

  rule {
    id     = "ReplicateArchive"
    status = "Enabled"
    filter { prefix = "archive/" }   # ← only this prefix is replicated
    destination { bucket = aws_s3_bucket.destination.arn }
  }
}

# ❌ BROKEN — uploaded to bucket ROOT, does not match "archive/" prefix
resource "aws_s3_object" "index" {
  bucket = aws_s3_bucket.source.id
  key    = "index.html"              # ← no "archive/" prefix — never replicated
}

# ✅ FIXED — uploaded under the prefix the replication rule actually filters on
resource "aws_s3_object" "index" {
  bucket = aws_s3_bucket.source.id
  key    = "archive/index.html"      # ← matches the filter — replicates normally
}
```

Replication with a `Filter.Prefix` is **not a suggestion** — objects
outside that prefix are silently skipped. There's no error, no warning,
no failed replication metric to alert on. The object simply never leaves
the source bucket, and everything else about the setup looks perfectly
healthy.

</details>

---

## 📁 Project Structure

```
Lab 06 - S3 Replication/
├── README.md
├── broken/
│   ├── main.tf          # ❌ Object uploaded outside the replication filter prefix
│   ├── variables.tf
│   ├── outputs.tf
│   └── versions.tf
├── fixed/
│   ├── main.tf          # ✅ Object uploaded under the matching prefix
│   ├── variables.tf
│   ├── outputs.tf
│   └── versions.tf
└── docs/
    ├── troubleshooting.md
    └── learning-notes.md
```

---

## 🚀 Deploy the Broken Lab

```bash
cd broken
terraform init && terraform apply

# Wait a few minutes for replication to attempt (it won't - filter mismatch)
aws s3 ls s3://$(terraform output -raw destination_bucket_name)/
# Empty — nothing replicated
```

---

## ✅ Deploy the Fixed Version

```bash
cd ../fixed
terraform init && terraform apply

# Wait ~15 seconds to a few minutes for replication (usually fast, SLA is 15 min)
sleep 30
aws s3 ls s3://$(terraform output -raw destination_bucket_name)/ --recursive
# archive/index.html appears
```

---

## 🧹 Teardown

```bash
terraform destroy
```

---

## 👤 Author

**Emmanuel Mulenga** — Multi-Cloud Engineer
- 🌐 [![LinkedIn](https://img.shields.io/badge/LinkedIn-0A66C2?style=flat&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/emmanuel-mulenga)
- 💻 [![GitHub Profile](https://img.shields.io/badge/GitHub-e--mulenga-181717?style=flat&logo=github)](https://github.com/e-mulenga)