# 🔍 S3 Lab 04: Sharing

[![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](https://terraform.io)
[![AWS](https://img.shields.io/badge/AWS-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white)](https://aws.amazon.com)
[![Level](https://img.shields.io/badge/Level-Associate-blue?style=for-the-badge)]()
[![Difficulty](https://img.shields.io/badge/Difficulty-Beginner-green?style=for-the-badge)]()

> A file was shared via a presigned URL, but the link no longer works —
> even though the bucket is fully private (Public Access Block fully on),
> exactly as intended for presigned-URL sharing. Your mission: find why
> the link stopped working.

---

## 🧭 S3 Lab Series

| Lab | Topic |
|---|---|
| Lab 01 | Access — public policy silently re-blocked post-deploy |
| Lab 02 | Bucket Region — endpoint built for the wrong region |
| Lab 03 | Recovery — wrong content deployed, correct version still exists |
| **Lab 04** | Sharing — presigned URL expires before it can be used | ⬅️ **You are here** |
| Lab 05 | Permissions — explicit Deny overrides a public Allow |
| Lab 06 | Replication — object never matches the replication filter |

---

## 🎯 Lab Objective

The bucket is intentionally **fully private** — all four Public Access
Block settings are `true`. Access is meant to happen only via a
**presigned URL**, generated once at deployment time.

The presigned URL is provided as an output — but clicking it returns
`AccessDenied` / `Request has expired`.

**Your task:** Find why the presigned URL doesn't work and fix the sharing mechanism.

---

## 🐛 The Bug

<details>
<summary>⚠️ Click to reveal the bug (try to find it yourself first!)</summary>

### Root Cause

**The presigned URL was generated with a 5-second expiry.**

```python
# From the original lab's generation logic
url = s3.generate_presigned_url(
    'get_object',
    Params={'Bucket': bucket, 'Key': 'index.html'},
    ExpiresIn=5,     # ❌ 5 SECONDS — expired before anyone could click it
)
```

By the time the URL is captured in deployment output, displayed to a
user, and clicked, far more than 5 seconds has passed. The URL is
already expired — S3 returns `AccessDenied` with a message indicating
the request has expired, which looks identical to a permissions problem
at first glance.

```hcl
# ❌ BROKEN
data "external" "presigned_url" {
  program = ["bash", "${path.module}/../scripts/generate_presigned_url.sh"]
  query   = { bucket = aws_s3_bucket.lab.id, key = "index.html", expires_in = "5" }
}

# ✅ FIXED — a sane, usable expiry window
data "external" "presigned_url" {
  program = ["bash", "${path.module}/../scripts/generate_presigned_url.sh"]
  query   = { bucket = aws_s3_bucket.lab.id, key = "index.html", expires_in = "3600" }
}
```

### Why This Is a Realistic Bug

Presigned URLs are time-bound by design — that's the whole point. But
picking an expiry that's technically "working as designed" yet far too
short for the actual sharing use case (an email link, a support ticket
attachment, a download shared in Slack) produces exactly this kind of
confusing "it worked a second ago" failure.

</details>

---

## 📁 Project Structure

```
Lab 04 - S3 Sharing/
├── README.md
├── assets/
│   └── index.html
├── scripts/
│   └── generate_presigned_url.sh   # Shared by both broken/fixed
├── broken/
│   ├── main.tf          # ❌ Presigned URL expires in 5 seconds
│   ├── variables.tf
│   ├── outputs.tf
│   └── versions.tf
├── fixed/
│   ├── main.tf           # ✅ Presigned URL expires in 1 hour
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

# Wait more than a few seconds, then try the URL
sleep 10
curl -I "$(terraform output -raw presigned_url)"
# Expected: 403 AccessDenied — request has expired
```

---

## ✅ Deploy the Fixed Version

```bash
cd ../fixed
terraform init && terraform apply

curl -I "$(terraform output -raw presigned_url)"
# Expected: 200 OK (works for up to 1 hour)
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