# 📚 Learning Notes — S3 Bucket Regions & Endpoints

## S3 Buckets Are Regional Resources

Every S3 bucket lives in exactly one AWS region, chosen at creation time
and (with rare exceptions) never changed afterward. The bucket *name* is
globally unique, but the *bucket* itself is not globally distributed.

---

## Virtual-Hosted-Style URLs Are Region-Specific

```
https://<bucket-name>.s3.<region>.amazonaws.com/<key>
```

If `<region>` doesn't match the region the bucket actually lives in, S3
will not simply "figure it out." Depending on the request type you get:

| Request Type | What Happens on Region Mismatch |
|---|---|
| Simple unsigned `GET` (e.g. browser, `curl`) | `301 Moved Permanently` redirect to the correct regional endpoint |
| Signed (SigV4) request (AWS CLI, SDKs) | `AuthorizationHeaderMalformed` — the signature was computed for the wrong region |
| Legacy path-style requests | Similar redirect/error behaviour, being phased out by AWS |

---

## How This Bug Happens in Real Environments

- A Terraform module or CloudFormation stack has a "default region"
  variable used almost everywhere — except the S3 bucket resource, which
  was pinned to a specific region for compliance/latency reasons
- A bucket created manually in the Console defaults to whatever region
  was last selected, which may not match the rest of the infrastructure
- A CDN, application config, or `.env` file hardcodes `us-east-1` as a
  habit, without checking where the actual bucket lives
- Multi-region deployments where some resources are region-pinned and
  others are not, and nobody keeps a single source of truth for "which
  region is bucket X actually in?"

---

## Finding the Truth: `get-bucket-location`

Regardless of what any application code, Terraform variable or teammate's
Slack message claims, this command tells you where a bucket *actually* is:

```bash
aws s3api get-bucket-location --bucket <bucket-name>
```

> Note: buckets created in `us-east-1` sometimes return an empty/`null`
> `LocationConstraint` for historical reasons — an empty response there
> should be treated as `us-east-1`, not "no region."

---

## S3 Labs Series (So Far)

| Lab | Topic |
|---|---|
| Lab 01 | Public policy re-blocked and deleted post-deploy |
| **Lab 02** | **Bucket accessed via a URL built for the wrong region** |
| Lab 03 | Recovery *(coming soon)* |
| Lab 04 | Sharing *(coming soon)* |
| Lab 05 | Permissions *(coming soon)* |
| Lab 06 | Replication *(coming soon)* |
