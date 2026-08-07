# 🔍 S3 Lab 02: Bucket Region

[![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](https://terraform.io)
[![AWS](https://img.shields.io/badge/AWS-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white)](https://aws.amazon.com)
[![Level](https://img.shields.io/badge/Level-Associate-blue?style=for-the-badge)]()
[![Difficulty](https://img.shields.io/badge/Difficulty-Beginner-green?style=for-the-badge)]()

> An S3 bucket serves a static page. The Public Access Block is fully open,
> the bucket policy correctly grants public read, and the object exists.
> Everything *looks* right — but the page still won't load in the browser.
> Your mission: find the region/endpoint mismatch causing the failure.

---

## 🧭 S3 Lab Series

| Lab | Topic | Repo |
|---|---|---|
| **Lab 01** | Access — public policy silently re-blocked post-deploy |
| **Lab 02** | Bucket Region — endpoint built for the wrong region | ⬅️ **You are here** |
| **Lab 03** | Recovery — wrong content deployed, correct version still exists |
| **Lab 04** | Sharing — presigned URL expires before it can be used |
| **Lab 05** | Permissions — explicit Deny overrides a public Allow |
| **Lab 06** | Replication — object never matches the replication filter |

---

## 🎯 Lab Objective

Unlike Lab 01, this bucket's policy and Public Access Block are both
correctly configured from the start — no post-deployment step touches them.

But requesting the page returns a **redirect error, connection failure, or
`AuthorizationHeaderMalformed`** depending on the client used.

**Your task:** Work out why a correctly-policied, correctly-public bucket
still fails to serve its object over the URL provided.

---

## 🐛 The Bug

<details>
<summary>⚠️ Click to reveal the bug (try to find it yourself first!)</summary>

### Root Cause

**The bucket is physically created in one AWS region, but the access URL is built for a different region.**

S3 virtual-hosted-style URLs are region-specific:
```
https://<bucket>.s3.<region>.amazonaws.com/<key>
```

If the bucket actually lives in, say, `eu-west-1`, but the URL is built
using `us-east-1`, S3 will respond with:
- A `301 Moved Permanently` / `PermanentRedirect` for simple `GET` requests, or
- `AuthorizationHeaderMalformed: ... expecting 'eu-west-1'` for signed
  (SigV4) requests — because the signature was computed for the wrong region

This is a very common real-world S3 incident: a bucket is created via one
pipeline or account default region, while application code, a CDN origin,
or a teammate's script hardcodes a different region in the endpoint URL.

```hcl
# ❌ BROKEN — bucket created via a provider aliased to a DIFFERENT region
# than the one used to build the access URL
resource "aws_s3_bucket" "lab" {
  provider = aws.bucket_region     # physically created in var.actual_bucket_region
  bucket   = "brokenlabs-s3-lab-02-..."
}

output "bucket_url" {
  # ❌ Uses var.aws_region (the "app" region) — NOT where the bucket lives
  value = "https://${aws_s3_bucket.lab.id}.s3.${var.aws_region}.amazonaws.com/index.html"
}

# ✅ FIXED — URL is built from the bucket's actual region
output "bucket_url" {
  value = "https://${aws_s3_bucket.lab.id}.s3.${var.actual_bucket_region}.amazonaws.com/index.html"
}
```

### Why This Is a Realistic Bug

- CloudFormation/Terraform stacks are often deployed from a "default"
  region variable used everywhere in a repo — except the one place a
  bucket's *actual* region ends up being different (a manually created
  bucket, a bucket imported from another stack, a multi-region setup)
- The bucket itself has no idea anything is wrong — `aws s3api
  get-bucket-location` will happily report the correct region
- The failure only shows up when a *client* builds the URL using an
  assumption about the bucket's region that turns out to be false

</details>

---

## 📁 Project Structure

```
Lab 02 - S3 Bucket Region/
├── README.md
├── assets/
│   └── index.html
├── broken/
│   ├── main.tf          # ❌ Bucket in one region, URL built for another
│   ├── variables.tf
│   ├── outputs.tf
│   └── versions.tf
├── fixed/
│   ├── main.tf          # ✅ URL matches the bucket's actual region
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
terraform init
terraform apply

curl -I $(terraform output -raw bucket_url)
# Expected: HTTP/1.1 301 Moved Permanently (or a redirect/region error)
```

---

## ✅ Deploy the Fixed Version

```bash
cd ../fixed
terraform init
terraform apply

curl -I $(terraform output -raw bucket_url)
# Expected: HTTP/1.1 200 OK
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