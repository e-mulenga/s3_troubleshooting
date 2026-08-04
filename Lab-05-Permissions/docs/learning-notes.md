# 📚 Learning Notes — Explicit Deny in AWS Policy Evaluation

## The AWS Policy Evaluation Order

When AWS evaluates whether a request is allowed, it follows this logic
(simplified):

```
1. Is there an explicit DENY anywhere that matches this request?
   → If yes: DENIED. Evaluation stops. Nothing else matters.

2. Is there an explicit ALLOW that matches this request?
   → If yes: ALLOWED (assuming step 1 didn't already deny it).

3. If neither an explicit Allow nor Deny matches:
   → DENIED by default (implicit deny).
```

**An explicit Deny beats an explicit Allow every single time** —
regardless of which policy it's in, how many Allow statements exist
elsewhere, or the order the statements appear in the JSON document.

## Why Would Anyone Write a Policy Like This?

This exact pattern often appears when:
- A template or generator naively adds both a permissive default AND a
  "safety" Deny without realising they target the same scope
- Someone copies a Deny statement meant for a *different* condition
  (e.g. deny from specific IPs) but forgets to add the distinguishing
  `Condition` block — turning a conditional Deny into an unconditional one
- Two people/teams both edit the same bucket policy independently,
  each adding what they believe is a complete, correct statement

## Best Practice: Use Explicit Deny Sparingly and Precisely

Explicit Deny statements are powerful and should be reserved for genuine
guardrails — e.g. denying access outside a VPC, denying non-TLS
connections, denying access from outside allowed regions — always scoped
with a `Condition` block so they don't accidentally swallow an unrelated
Allow.

```hcl
# A well-scoped Deny — only blocks non-TLS requests, doesn't
# affect the general public-read Allow for HTTPS requests
{
  Sid       = "DenyInsecureTransport"
  Effect    = "Deny"
  Principal = "*"
  Action    = "s3:*"
  Resource  = ["arn:aws:s3:::bucket", "arn:aws:s3:::bucket/*"]
  Condition = { Bool = { "aws:SecureTransport" = "false" } }
}
```

## S3 Labs Series (So Far)

| Lab | Topic |
|---|---|
| Lab 01 | Public policy re-blocked and deleted post-deploy |
| Lab 02 | Bucket accessed via a URL built for the wrong region |
| Lab 03 | Bad content overwrote good content — recovered via versioning |
| Lab 04 | Presigned URL expired before it could be used |
| **Lab 05** | **Explicit Deny statement cancelled a public Allow** |
| Lab 06 | Replication *(next)* |
