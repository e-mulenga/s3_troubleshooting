# 🔍 S3 Lab 05: Permissions

[![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](https://terraform.io)
[![AWS](https://img.shields.io/badge/AWS-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white)](https://aws.amazon.com)
[![Level](https://img.shields.io/badge/Level-Associate-blue?style=for-the-badge)]()
[![Difficulty](https://img.shields.io/badge/Difficulty-Beginner-green?style=for-the-badge)]()

> A public S3 static site returns 403 Forbidden — even though a bucket
> policy explicitly grants public read access. Your mission: find the
> conflicting statement that's overriding the intended access.

---

## 🧭 S3 Lab Series

| Lab | Topic |
|---|---|
| Lab 01 | Access — public policy silently re-blocked post-deploy |
| Lab 02 | Bucket Region — endpoint built for the wrong region |
| Lab 03 | Recovery — wrong content deployed, correct version still exists |
| Lab 04 | Sharing — presigned URL expires before it can be used |
| **Lab 05** | Permissions — explicit Deny overrides a public Allow | ⬅️ **You are here** |
| Lab 06 | Replication — object never matches the replication filter |

---

## 🎯 Lab Objective

The bucket policy has a statement granting `s3:GetObject` to everyone
(`Principal: "*"`). Public Access Block does **not** block bucket
policies (`BlockPublicPolicy = false`). Everything *should* work.

But every request returns **403 Forbidden**.

**Your task:** Find the second statement in the same bucket policy that's
silently cancelling out the first.

---

## 🐛 The Bug

<details>
<summary>⚠️ Click to reveal the bug (try to find it yourself first!)</summary>

### Root Cause

**The bucket policy contains both an `Allow` and an explicit `Deny` for
the same action, resource and principal — and in AWS policy evaluation,
an explicit Deny always wins, no matter how many Allow statements exist.**

```hcl
# ❌ BROKEN — Allow AND Deny for the exact same access, in the same policy
resource "aws_s3_bucket_policy" "lab" {
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "PublicReadAccess"; Effect = "Allow"; Principal = "*"
        Action = "s3:GetObject"; Resource = "${aws_s3_bucket.lab.arn}/*"
      },
      {
        Sid = "DenyPublicAccess"; Effect = "Deny"; Principal = "*"   # ← cancels the Allow above
        Action = "s3:GetObject"; Resource = "${aws_s3_bucket.lab.arn}/*"
      }
    ]
  })
}

# ✅ FIXED — remove the conflicting Deny statement
resource "aws_s3_bucket_policy" "lab" {
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid = "PublicReadAccess"; Effect = "Allow"; Principal = "*"
      Action = "s3:GetObject"; Resource = "${aws_s3_bucket.lab.arn}/*"
    }]
  })
}
```

### The Golden Rule of AWS Policy Evaluation

> **Explicit Deny always wins.** It doesn't matter how many `Allow`
> statements exist, in how many policies, at how many levels (IAM,
> bucket policy, SCP) — a single matching explicit `Deny` overrides
> all of them.

</details>

---

## 📁 Project Structure

```
Lab 05 - S3 Permissions/
├── README.md
├── assets/
│   └── index.html
├── broken/
│   ├── main.tf          # ❌ Bucket policy contains Allow AND Deny for same access
│   ├── variables.tf
│   ├── outputs.tf
│   └── versions.tf
├── fixed/
│   ├── main.tf          # ✅ Only the Allow statement remains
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

curl -I $(terraform output -raw bucket_url)
# HTTP/1.1 403 Forbidden — despite a public Allow statement existing
```

---

## ✅ Deploy the Fixed Version

```bash
cd ../fixed
terraform init && terraform apply

curl -I $(terraform output -raw bucket_url)
# HTTP/1.1 200 OK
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