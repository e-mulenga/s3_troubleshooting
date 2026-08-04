# ═══════════════════════════════════════════════════════════════
# FIXED LAB — S3 Lab 05: Permissions
# ─────────────────────────────────────
# Fix applied: removed the conflicting explicit Deny statement.
# Only the intended Allow statement remains.
# ═══════════════════════════════════════════════════════════════

data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "lab" {
  bucket = "brokenlabs-s3-lab-05-${data.aws_caller_identity.current.account_id}"
}

resource "aws_s3_bucket_public_access_block" "lab" {
  bucket                  = aws_s3_bucket.lab.id
  block_public_acls       = true
  block_public_policy     = false
  ignore_public_acls      = true
  restrict_public_buckets = false
}

# ✅ THE FIX: only the Allow statement remains — no conflicting Deny.
resource "aws_s3_bucket_policy" "lab" {
  bucket = aws_s3_bucket.lab.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "PublicReadAccess"
      Effect    = "Allow"
      Principal = "*"
      Action    = "s3:GetObject"
      Resource  = "${aws_s3_bucket.lab.arn}/*"
    }]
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
