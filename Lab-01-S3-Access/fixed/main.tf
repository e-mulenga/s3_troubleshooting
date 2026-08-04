# ═══════════════════════════════════════════════════════════════
# FIXED LAB — S3 Lab 01: Access
# ─────────────────────────────────
# Fix applied: Removed the post-provisioning lockdown step that
# re-enabled BlockPublicPolicy and deleted the bucket policy.
#
# The bucket policy granting public read now remains in effect,
# and Public Access Block settings are never overwritten after
# the intended configuration is applied.
# ═══════════════════════════════════════════════════════════════

resource "aws_s3_bucket" "lab" {
  bucket = "brokenlabs-s3-lab-01-${data.aws_caller_identity.current.account_id}"
}

data "aws_caller_identity" "current" {}

resource "aws_s3_bucket_public_access_block" "lab" {
  bucket                  = aws_s3_bucket.lab.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "lab" {
  bucket = aws_s3_bucket.lab.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "PublicReadGetObject"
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

# ✅ THE FIX: No post-provisioning step re-blocks public policy
# or deletes the bucket policy. What is provisioned is what stays
# in effect — nothing silently overwrites it afterward.
