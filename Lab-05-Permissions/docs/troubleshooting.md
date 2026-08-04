# 🔍 Troubleshooting Guide — S3 Lab 05

## Step 1 — Confirm the Symptom

```bash
curl -I $(terraform output -raw bucket_url)
# HTTP/1.1 403 Forbidden
```

## Step 2 — Rule Out Public Access Block

```bash
aws s3api get-public-access-block --bucket $(terraform output -raw bucket_name)
# BlockPublicPolicy: false — policies ARE allowed through. Not the bug here.
```

## Step 3 — Read the Full Bucket Policy Carefully

```bash
aws s3api get-bucket-policy --bucket $(terraform output -raw bucket_name) \
  --query Policy --output text | jq .

# {
#   "Version": "2012-10-17",
#   "Statement": [
#     {
#       "Sid": "PublicReadAccess",
#       "Effect": "Allow",         ← looks correct...
#       "Principal": "*",
#       "Action": "s3:GetObject",
#       "Resource": "arn:aws:s3:::.../*"
#     },
#     {
#       "Sid": "DenyPublicAccess",
#       "Effect": "Deny",          ← ...but THIS statement blocks the same access!
#       "Principal": "*",
#       "Action": "s3:GetObject",
#       "Resource": "arn:aws:s3:::.../*"
#     }
#   ]
# }
```

Two statements, same action, same resource, same principal — one Allow,
one Deny. **The Deny always wins.**

## Step 4 — Confirm With IAM Policy Simulator (Optional)

```bash
aws iam simulate-custom-policy \
  --policy-input-list "$(aws s3api get-bucket-policy --bucket $(terraform output -raw bucket_name) --query Policy --output text)" \
  --action-names s3:GetObject \
  --resource-arns "arn:aws:s3:::$(terraform output -raw bucket_name)/index.html"

# Decision: explicitDeny
```

## Fix

```bash
cd ../fixed && terraform init && terraform apply
```

Or manually replace the policy via CLI, removing the `DenyPublicAccess`
statement entirely, then:

```bash
curl -I $(terraform output -raw bucket_url)
# HTTP/1.1 200 OK
```
