# 🔍 Troubleshooting Guide — S3 Lab 02

## Step 1 — Confirm the Symptom

```bash
curl -I $(terraform output -raw bucket_url)

# BROKEN state — one of:
# HTTP/1.1 301 Moved Permanently
# curl: (35) OpenSSL SSL_connect: SSL_ERROR_SYSCALL
# <Error><Code>AuthorizationHeaderMalformed</Code>
#   <Message>...the region 'us-east-1' is wrong; expecting 'eu-west-1'</Message></Error>
```

The bucket policy and Public Access Block already look correct in the
Terraform config — this is NOT a permissions problem.

---

## Step 2 — Rule Out Permissions

```bash
# Confirm the policy is actually in place
aws s3api get-bucket-policy --bucket $(terraform output -raw bucket_name) \
  --region $(terraform output -raw bucket_actual_region)

# Confirm Public Access Block is fully open
aws s3api get-public-access-block --bucket $(terraform output -raw bucket_name) \
  --region $(terraform output -raw bucket_actual_region)
```

Both come back exactly as expected. So the bug is not in IAM/S3 policy —
it must be in *how the object is being requested*.

---

## Step 3 — Ask AWS Where the Bucket Actually Lives

```bash
aws s3api get-bucket-location --bucket $(terraform output -raw bucket_name)

# Output:
# { "LocationConstraint": "eu-west-1" }
```

**Compare this to the region embedded in the URL you were given:**

```bash
echo "URL region used:    $(terraform output -raw bucket_url | grep -oE 's3\.[a-z0-9-]+\.amazonaws')"
echo "Bucket actual region: $(terraform output -raw bucket_actual_region)"
```

They don't match — that's the bug.

---

## Fix Options

**Option A — Deploy the fixed Terraform config:**
```bash
cd ../fixed && terraform init && terraform apply
```

**Option B — Manually build the correct URL:**
```bash
BUCKET=$(terraform output -raw bucket_name)
REAL_REGION=$(aws s3api get-bucket-location --bucket $BUCKET \
  --query LocationConstraint --output text)

curl -I "https://${BUCKET}.s3.${REAL_REGION}.amazonaws.com/index.html"
# HTTP/1.1 200 OK
```

---

## Quick Verify After Fix

```bash
curl -I $(terraform output -raw bucket_url)
# HTTP/1.1 200 OK
```
