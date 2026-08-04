# 📚 Learning Notes — S3 Presigned URLs

## What a Presigned URL Actually Is

A presigned URL is a normal S3 request (`GetObject`, `PutObject`, etc.)
that has been **signed in advance** using the credentials of whoever
generated it, with the signature embedded in the URL's query string.
Anyone holding the URL can perform that exact request — no AWS
credentials of their own required — **until it expires**.

## Choosing an Expiry Window

| Use Case | Reasonable Expiry |
|---|---|
| One-time internal download link | 5–15 minutes |
| Shared via email/Slack for same-day use | 1–24 hours |
| Upload link handed to an external partner | A few hours, tightly scoped |
| Maximum allowed by SigV4 | 7 days |

There is no single "correct" value — it depends entirely on how the URL
will actually be used. The mistake in this lab (5 seconds) isn't wrong
*in principle*, it's simply useless for any real sharing scenario.

## Presigned URLs vs Bucket Policies

| | Presigned URL | Public Bucket Policy |
|---|---|---|
| Scope | Single object, single action, time-limited | Potentially entire bucket, indefinite |
| Revocable early? | Only by rotating/disabling the signing credentials | Yes, edit/remove the policy anytime |
| Best for | Temporary, controlled sharing | Genuinely public content (static sites, public downloads) |

For temporary sharing, presigned URLs are almost always the better choice
over making a bucket or object public — this lab's fully-private Public
Access Block configuration reflects that best practice.

## S3 Labs Series (So Far)

| Lab | Topic |
|---|---|
| Lab 01 | Public policy re-blocked and deleted post-deploy |
| Lab 02 | Bucket accessed via a URL built for the wrong region |
| Lab 03 | Bad content overwrote good content — recovered via versioning |
| **Lab 04** | **Presigned URL expired before it could be used** |
| Lab 05 | Permissions *(next)* |
| Lab 06 | Replication *(next)* |
