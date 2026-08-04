# ═══════════════════════════════════════════════════════════════
# FIXED LAB — S3 Lab 04: Sharing (Presigned URL)
# ──────────────────────────────────────────────────
# Fix applied: presigned URL now expires in 3600 seconds (1 hour) —
# a sane, usable window for actual sharing use cases.
# ═══════════════════════════════════════════════════════════════

data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "lab" {
  bucket = "brokenlabs-s3-lab-04-${data.aws_caller_identity.current.account_id}"
}

resource "aws_s3_bucket_public_access_block" "lab" {
  bucket                  = aws_s3_bucket.lab.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.lab.id
  key          = "index.html"
  content_type = "text/html"
  content      = file("${path.module}/../assets/index.html")
}

# ✅ THE FIX: expires_in = "3600" — a full hour, usable for real sharing
data "external" "presigned_url" {
  program = ["bash", "${path.module}/../scripts/generate_presigned_url.sh"]
  query = {
    bucket     = aws_s3_bucket.lab.id
    key        = "index.html"
    expires_in = "3600"
    region     = var.aws_region
  }

  depends_on = [aws_s3_object.index]
}
