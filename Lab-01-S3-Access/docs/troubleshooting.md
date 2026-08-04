# 🔍 Troubleshooting Guide — S3 Lab 01

## Step 1 — Confirm the Symptom

```bash
curl -I $(terraform output -raw bucket_url)
# 403 Forbidden — even though the deployment succeeded with no errors
```

---

## Step 2 — Check Public Access Block Settings

```bash
aws s3api get-public-access-block --bucket $(terraform output -raw bucket_name)

# BROKEN state:
# {
#   "PublicAccessBlockConfiguration": {
#     "BlockPublicAcls": false,
#     "IgnorePublicAcls": false,
#     "BlockPublicPolicy": true,     ← unexpectedly true!
#     "RestrictPublicBuckets": false
#   }
# }
```

**This is the first clue** — `BlockPublicPolicy` is `true`, which means S3
will ignore any bucket policy for the purposes of granting public access,
regardless of what that policy says.

---

## Step 3 — Check if the Bucket Policy Still Exists

```bash
aws s3api get-bucket-policy --bucket $(terraform output -raw bucket_name)

# BROKEN state:
# An error occurred (NoSuchBucketPolicy) when calling the GetBucketPolicy
# operation: The bucket policy does not exist
```

**The policy is gone.** Even if `BlockPublicPolicy` were `false`, there is
no policy left to grant public read at all.

---

## Step 4 — Identify the Culprit

Review deployment logs, Lambda CloudTrail events, or (in this Terraform
version) the `null_resource.post_setup_lockdown` provisioner — something
ran *after* the bucket and policy were created and changed both settings.

```bash
# In the original CloudFormation lab, check the custom resource Lambda logs
aws logs tail /aws/lambda/<LabSetupFunction-name> --since 1h
```

---

## Fix Options

**Option A — Deploy the fixed Terraform config:**
```bash
cd ../fixed && terraform init && terraform apply
```

**Option B — Manually correct via AWS CLI:**
```bash
BUCKET=$(terraform output -raw bucket_name)

aws s3api put-public-access-block \
  --bucket $BUCKET \
  --public-access-block-configuration \
  BlockPublicAcls=false,IgnorePublicAcls=false,BlockPublicPolicy=false,RestrictPublicBuckets=false

aws s3api put-bucket-policy --bucket $BUCKET --policy '{
  "Version": "2012-10-17",
  "Statement": [{
    "Sid": "PublicReadGetObject",
    "Effect": "Allow",
    "Principal": "*",
    "Action": "s3:GetObject",
    "Resource": "arn:aws:s3:::'"$BUCKET"'/*"
  }]
}'
```

---

## Quick Verify After Fix

```bash
curl -I $(terraform output -raw bucket_url)
# HTTP/1.1 200 OK
```
