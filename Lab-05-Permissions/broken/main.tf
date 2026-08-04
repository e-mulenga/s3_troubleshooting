# ═══════════════════════════════════════════════════════════════
# BROKEN LAB — S3 Lab 05: Permissions
# ─────────────────────────────────────
# INTENTIONALLY BROKEN — an explicit Deny cancels out the Allow
# statement in the same bucket policy.
# ═══════════════════════════════════════════════════════════════

data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "lab" {
  bucket = "brokenlabs-s3-lab-05-${data.aws_caller_identity.current.account_id}"
}

resource "aws_s3_bucket_public_access_block" "lab" {
  bucket                  = aws_s3_bucket.lab.id
  block_public_acls       = true
  block_public_policy     = false   # Policies are allowed through — not the bug
  ignore_public_acls      = true
  restrict_public_buckets = false
}

# ⚠️ BUG: statement 1 grants public read, statement 2 explicitly denies
# the exact same access. Explicit Deny always wins in AWS policy evaluation.
resource "aws_s3_bucket_policy" "lab" {
  bucket = aws_s3_bucket.lab.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadAccess"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.lab.arn}/*"
      },
      {
        Sid       = "DenyPublicAccess"     # ❌ Cancels the Allow above
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.lab.arn}/*"
      }
    ]
  })

  depends_on = [aws_s3_bucket_public_access_block.lab]
}

resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.lab.id
  key          = "index.html"
  content_type = "text/html"
  content      = file("${path.module}/../assets/index.html")

  depends_on = [aws_s3_bucket_policy.lab]
}
