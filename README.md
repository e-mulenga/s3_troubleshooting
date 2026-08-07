# S3 Labs

Hands-on troubleshooting labs for Amazon S3.

## Why These Labs

Amazon S3 is one of the most widely used AWS services, and S3 access control is one of the most common sources of real-world incidents. Subtle misconfigurations are responsible for a significant portion of "why can't I access this?" tickets.

These labs reproduce those exact scenarios. Each lab deploys a realistic but broken environment using Terraform. Your job is to diagnose the problem using the AWS Console, identify the root cause, and apply the fix — the same way you would in a production environment.

## Labs

| # | Lab | Level | Difficulty |
|---|---|---|---|
| 01 | [Lab-01-S3— Access](./Lab-01-S3-Access/) | Associate | Beginner |
| 02 | [Lab 02 — Bucket Region](./Lab-02-Endpoint/) | Associate | Beginner |
| 03 | [Lab 03 — Recovery](./Lab-03-Recovery/) | Associate | Beginner |
| 04 | [Lab 04 — Sharing](./Lab-04-Sharing/) | Associate | Beginner |
| 05 | [Lab 05 — Permissions](./Lab-05-Permissions/) | Associate | Beginner |
| 06 | [Lab 06 — Replication](./Lab-06-Replication/) | Associate | Intermediate |

## Prerequisites

- An AWS account with access to the AWS Console
- Basic familiarity with the AWS Console and S3 concepts
- Terraform >= 1.5.0 and AWS CLI configured

## Cleanup

After completing a lab, destroy the Terraform stack to avoid ongoing charges:

```bash
terraform destroy
```

## Author

**Emmanuel Mulenga** — Multi-Cloud Engineer
- 🌐 [![LinkedIn](https://img.shields.io/badge/LinkedIn-0A66C2?style=flat&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/emmanuel-mulenga)
- 💻 [![GitHub Profile](https://img.shields.io/badge/GitHub-e--mulenga-181717?style=flat&logo=github)](https://github.com/e-mulenga)