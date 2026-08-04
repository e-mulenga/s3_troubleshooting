# ═══════════════════════════════════════════════════════════════
# BROKEN LAB — S3 Lab 03: Recovery
# ───────────────────────────────────
# INTENTIONALLY BROKEN — wrong content is live, but versioning
# means the correct content is still recoverable.
# ═══════════════════════════════════════════════════════════════

data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "lab" {
  bucket = "brokenlabs-s3-lab-03-${data.aws_caller_identity.current.account_id}"
}

resource "aws_s3_bucket_versioning" "lab" {
  bucket = aws_s3_bucket.lab.id
  versioning_configuration { status = "Enabled" }
}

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

# ⚠️ BUG: correct content uploaded first...
resource "aws_s3_object" "index_good" {
  bucket       = aws_s3_bucket.lab.id
  key          = "index.html"
  content_type = "text/html"
  content      = file("${path.module}/../assets/good.html")

  depends_on = [aws_s3_bucket_policy.lab]
}

# ...then immediately overwritten with the wrong content — same key!
# Because versioning is enabled, the good version above still exists,
# just no longer as the current/LATEST version.
resource "aws_s3_object" "index_bad" {
  bucket       = aws_s3_bucket.lab.id
  key          = "index.html"
  content_type = "text/html"
  content      = file("${path.module}/../assets/bad.html")

  depends_on = [aws_s3_object.index_good]
}
