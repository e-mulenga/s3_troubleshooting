# ═══════════════════════════════════════════════════════════════
# BROKEN LAB — S3 Lab 02: Bucket Region
# ────────────────────────────────────────
# INTENTIONALLY BROKEN — page fails to load despite correct
# bucket policy and Public Access Block configuration.
#
# The bucket is created via a provider aliased to
# var.actual_bucket_region (e.g. eu-west-1), but the output URL
# used to access it is built with var.aws_region (e.g. us-east-1)
# — the region the rest of the "application" assumes.
#
# S3's virtual-hosted-style endpoint is region-specific. A URL
# built for the wrong region returns a redirect or signature
# error instead of the object.
# ═══════════════════════════════════════════════════════════════

data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "lab" {
  provider = aws.bucket_region   # ⚠️  Bucket physically lives in var.actual_bucket_region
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

# ⚠️  BUG IS IN outputs.tf — bucket_url is built using var.aws_region
# (the "app default" region) instead of var.actual_bucket_region
# (where the bucket, security config and object above actually live).
