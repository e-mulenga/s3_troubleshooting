# ═══════════════════════════════════════════════════════════════
# FIXED LAB — S3 Lab 02: Bucket Region
# ────────────────────────────────────────
# Fix applied: the URL builder now uses var.actual_bucket_region —
# the SAME region the bucket, provider and all resources use —
# instead of a separate, mismatched var.aws_region.
# ═══════════════════════════════════════════════════════════════

data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "lab" {
  provider = aws.bucket_region
  bucket   = "brokenlabs-s3-lab-02-${data.aws_caller_identity.current.account_id}"
}

resource "aws_s3_bucket_public_access_block" "lab" {
  provider                 = aws.bucket_region
  bucket                    = aws_s3_bucket.lab.id
  block_public_acls        = false
  block_public_policy      = false
  ignore_public_acls       = false
  restrict_public_buckets  = false
}

resource "aws_s3_bucket_policy" "lab" {
  provider = aws.bucket_region
  bucket   = aws_s3_bucket.lab.id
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
  provider     = aws.bucket_region
  bucket       = aws_s3_bucket.lab.id
  key          = "index.html"
  content_type = "text/html"
  content      = file("${path.module}/../assets/index.html")

  depends_on = [aws_s3_bucket_policy.lab]
}

# ✅ THE FIX: outputs.tf now builds bucket_url using
# var.actual_bucket_region — matching where the bucket really lives.
