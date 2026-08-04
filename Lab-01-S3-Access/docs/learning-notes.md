# 📚 Learning Notes — S3 Public Access Block

## The Four Public Access Block Settings

| Setting | Effect |
|---|---|
| `BlockPublicAcls` | Blocks new public ACLs from being applied |
| `IgnorePublicAcls` | Ignores any existing public ACLs |
| `BlockPublicPolicy` | Blocks/ignores bucket policies that grant public access |
| `RestrictPublicBuckets` | Restricts access to the bucket to only AWS services and authorised users |

**Key insight:** `BlockPublicPolicy = true` does not delete your bucket
policy — it makes S3 **ignore** the public-granting parts of it. Combined
with an actual policy deletion (as in this lab), you get a bucket that is
private in every practical sense, even though its account-level and
initial bucket-level settings might look permissive.

---

## Why "It Deployed Successfully" Doesn't Mean "It's Still Configured That Way"

This lab demonstrates a very real production pattern:

```
Time 0: IaC deploys bucket + policy → public access works ✅
Time 1: A separate automated process runs (compliance scanner,
        "harden buckets" Lambda, scheduled Config remediation,
        a colleague's script) → changes settings silently
Time 2: User reports "I can't access the file" → deployment
        logs show success, config in version control looks correct
```

The fix is not just "make the policy correct" — it is also "find and
remove whatever keeps changing it after the fact." In real environments
this often means:
- Auditing CloudTrail for `PutPublicAccessBlock` and `DeleteBucketPolicy` events
- Checking for AWS Config auto-remediation rules
- Checking for scheduled Lambda functions or Systems Manager automation
- Checking for a second IaC pipeline that manages the same resource

---

## Terraform-Specific Note

In this Terraform conversion, the "silent culprit" is modelled as a
`null_resource` with a `local-exec` provisioner running AWS CLI commands
after the bucket policy is created — a deliberately obvious stand-in for
the original CloudFormation Lambda custom resource, which did the exact
same thing (`put_public_access_block` with `BlockPublicPolicy=True` and
`delete_bucket_policy`) as its `Create`/`Update` handler logic.

---

## S3 Labs Series (So Far)

| Lab | Topic |
|---|---|
| **Lab 01** | **Public Access Block re-enabled + policy deleted post-deploy** |
| Lab 02 | Endpoint *(coming soon)* |
| Lab 03 | Recovery *(coming soon)* |
| Lab 04 | Sharing *(coming soon)* |
| Lab 05 | Permissions *(coming soon)* |
| Lab 06 | Replication *(coming soon)* |
