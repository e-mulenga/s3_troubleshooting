# 🔍 S3 Lab 03: Recovery

[![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](https://terraform.io)
[![AWS](https://img.shields.io/badge/AWS-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white)](https://aws.amazon.com)
[![Level](https://img.shields.io/badge/Level-Associate-blue?style=for-the-badge)]()
[![Difficulty](https://img.shields.io/badge/Difficulty-Beginner-green?style=for-the-badge)]()

> A static site hosted in S3 recently had a content update go wrong — the
> site is now showing the wrong page. Versioning is enabled on the bucket.
> Your mission: find and restore the correct content using S3 versioning.

---

## 🧭 S3 Lab Series

| Lab | Topic |
|---|---|
| Lab 01 | Access — public policy silently re-blocked post-deploy |
| Lab 02 | Bucket Region — endpoint built for the wrong region |
| **Lab 03** | Recovery — wrong content deployed, correct version still exists | ⬅️ **You are here** | 
| Lab 04 | Sharing — presigned URL expires before it can be used |
| Lab 05 | Permissions — explicit Deny overrides a public Allow |
| Lab 06 | Replication — object never matches the replication filter |

---

## 🎯 Lab Objective

The bucket has **versioning enabled**. During the last deployment, the
correct page (`index.html`) was uploaded — and then immediately
overwritten with the wrong content in the same deployment.

Visiting the site now shows a **"Coming Soon"** placeholder page instead
of the real content.

**Your task:** Use S3 object versions to find the correct content and
restore it as the current version.

---

## 🐛 The Bug

<details>
<summary>⚠️ Click to reveal the bug (try to find it yourself first!)</summary>

### Root Cause

**The deployment process uploaded the correct content, then immediately
overwrote it with the wrong content — both to the same key.**

```hcl
# ❌ BROKEN — uploads GOOD content, then immediately overwrites with BAD content
resource "aws_s3_object" "index_good" {
  bucket  = aws_s3_bucket.lab.id
  key     = "index.html"
  content = file("${path.module}/../assets/good.html")
}

resource "aws_s3_object" "index_bad" {
  bucket     = aws_s3_bucket.lab.id
  key        = "index.html"        # ← same key!
  content    = file("${path.module}/../assets/bad.html")
  depends_on = [aws_s3_object.index_good]
}
```

Because **versioning is enabled**, the correct content is not gone — it's
simply no longer the `LATEST`/current version. A new version (the bad
content) was created on top of it.

```hcl
# ✅ FIXED — only the correct content is ever uploaded
resource "aws_s3_object" "index" {
  bucket  = aws_s3_bucket.lab.id
  key     = "index.html"
  content = file("${path.module}/../assets/good.html")
}
```

### Why This Matters

This is exactly why versioning exists: a bad deployment, a mistaken
overwrite, or an automated process gone wrong doesn't have to mean
permanent data loss. As long as versioning was enabled *before* the bad
write happened, the previous version is recoverable.

</details>

---

## 📁 Project Structure

```
Lab 03 - S3 Recovery/
├── README.md
├── assets/
│   ├── good.html
│   └── bad.html
├── broken/
│   ├── main.tf          # ❌ Good content uploaded, then overwritten with bad content
│   ├── variables.tf
│   ├── outputs.tf
│   └── versions.tf
├── fixed/
│   ├── main.tf          # ✅ Only correct content is ever uploaded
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

curl $(terraform output -raw bucket_url)
# Shows "Coming Soon" — the wrong page
```

### Recover the Correct Content Manually

```bash
BUCKET=$(terraform output -raw bucket_name)

# List all versions of the object
aws s3api list-object-versions --bucket $BUCKET --prefix index.html

# Identify the OLDER version ID (the correct/good content)
# Then restore it by copying that version on top as the new current version:
aws s3api copy-object \
  --bucket $BUCKET \
  --copy-source "$BUCKET/index.html?versionId=<GOOD_VERSION_ID>" \
  --key index.html

curl $(terraform output -raw bucket_url)
# Now shows the correct content
```

---

## ✅ Deploy the Fixed Version

```bash
cd ../fixed
terraform init && terraform apply

curl $(terraform output -raw bucket_url)
# Shows the correct page from the start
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