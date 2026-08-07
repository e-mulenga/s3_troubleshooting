# 🔍 S3 Lab 01: Access

[![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](https://terraform.io)
[![AWS](https://img.shields.io/badge/AWS-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white)](https://aws.amazon.com)
[![Level](https://img.shields.io/badge/Level-Associate-blue?style=for-the-badge)]()
[![Difficulty](https://img.shields.io/badge/Difficulty-Beginner-green?style=for-the-badge)]()

> An S3 bucket is configured to serve static assets publicly. Users report they
> cannot access the files even though the deployment succeeded. Your mission:
> diagnose why public access is failing despite an apparently correct setup.

---

## 🎯 Lab Objective

An S3 bucket has:
- ✅ Public Access Block disabled at the bucket level
- ✅ A bucket policy granting `s3:GetObject` to everyone (`Principal: "*"`)
- ✅ An `index.html` file uploaded

But requesting the object returns **403 Forbidden** or **AccessDenied**.

**Your task:** Find why public read access fails despite the policy being in place.

---

## 🧭 S3 Lab Series

| Lab | Topic | Repo |
|---|---|---|
| **Lab 01** | Access — public policy silently re-blocked post-deploy | ⬅️ **You are here** |
| **Lab 02** | Bucket Region — endpoint built for the wrong region |
| **Lab 03** | Recovery — wrong content deployed, correct version still exists |
| **Lab 04** | Sharing — presigned URL expires before it can be used |
| **Lab 05** | Permissions — explicit Deny overrides a public Allow |
| **Lab 06** | Replication — object never matches the replication filter |

---

## 🐛 The Bug

<details>
<summary>⚠️ Click to reveal the bug (try to find it yourself first!)</summary>

### Root Cause

**A setup process runs AFTER the bucket policy is created and silently re-blocks public access.**

The deployment includes a post-provisioning step (originally a Lambda-backed
custom resource in CloudFormation) that:
1. Uploads `index.html` ✅
2. Sets `BlockPublicPolicy = true` on the bucket's Public Access Block ❌
3. **Deletes the bucket policy entirely** ❌

Because `BlockPublicPolicy` is now `true`, any bucket policy — even a correct
one — is ignored by S3 for public access purposes. And since the policy was
also deleted, there is no policy left to grant public read at all.

The bucket *looks* publicly configured at the top level (the initial
`PublicAccessBlockConfiguration` shows everything `false`), but the
post-deployment step overwrites that configuration and removes the policy —
a classic "it deployed fine but something changed it afterward" incident.

```hcl
# ❌ BROKEN — post-provisioning step blocks policy AND deletes it
resource "null_resource" "lock_down_after_setup" {
  provisioner "local-exec" {
    command = <<-EOT
      aws s3api put-public-access-block --bucket ${aws_s3_bucket.lab.id} \
        --public-access-block-configuration BlockPublicAcls=false,IgnorePublicAcls=false,BlockPublicPolicy=true,RestrictPublicBuckets=false
      aws s3api delete-bucket-policy --bucket ${aws_s3_bucket.lab.id}
    EOT
  }
}

# ✅ FIXED — do not re-block public policy, keep the bucket policy intact
# (no lock-down step; public_access_block matches what the policy needs)
```

### Why This Is a Realistic Bug

This mirrors a very common real-world incident pattern:
- A bucket is deployed correctly by IaC
- A separate process (a script, a security tool, a compliance Lambda, a
  well-meaning "harden all buckets" automation) runs afterward
- That process changes settings without anyone noticing
- Users start reporting access failures with no obvious recent change to blame

</details>

---

## 📁 Project Structure

```
Lab 01 - S3 Access/
├── README.md
├── broken/
│   ├── main.tf          # ❌ Post-setup step blocks policy + deletes it
│   ├── variables.tf
│   ├── outputs.tf
│   └── versions.tf
├── fixed/
│   ├── main.tf          # ✅ Public Access Block and policy left intact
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

# Try to access the file
curl -I $(terraform output -raw bucket_url)
# Expected: 403 Forbidden — even though the policy "looks" correct in the config
```

---

## ✅ Deploy the Fixed Version

```bash
cd ../fixed
terraform init
terraform apply

curl -I $(terraform output -raw bucket_url)
# Expected: 200 OK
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