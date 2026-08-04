# ═══════════════════════════════════════════════════════════════
# BROKEN LAB — S3 Lab 01: Access
# ─────────────────────────────────
# INTENTIONALLY BROKEN — public read access fails.
#
# The bucket is created with Public Access Block disabled and a
# policy granting public s3:GetObject. So far, correct.
#
# But a post-provisioning step then runs and:
#   1. Re-enables BlockPublicPolicy = true
#   2. Deletes the bucket policy entirely
#
# This mirrors the original CloudFormation lab's Lambda custom
# resource, which performed exactly this sequence after bucket
# creation — undoing the intended public access.
# ═══════════════════════════════════════════════════════════════

resource "aws_s3_bucket" "lab" {
  bucket = "brokenlabs-s3-lab-01-${data.aws_caller_identity.current.account_id}"
}

data "aws_caller_identity" "current" {}

# ── Public Access Block — initially fully open ────────────────
resource "aws_s3_bucket_public_access_block" "lab" {
  bucket                  = aws_s3_bucket.lab.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# ── Bucket Policy — grants public read ────────────────────────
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

# ── Upload the test object ────────────────────────────────────
resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.lab.id
  key          = "index.html"
  content_type = "text/html"
  content      = file("${path.module}/../assets/index.html")

  depends_on = [aws_s3_bucket_policy.lab]
}

# ⚠️  BUG IS HERE — post-provisioning "setup" step that re-locks
# public policy access and deletes the bucket policy, exactly as
# the original Lambda custom resource does on Create/Update.
resource "null_resource" "post_setup_lockdown" {
  triggers = {
    bucket = aws_s3_bucket.lab.id
  }

  provisioner "local-exec" {
    command = <<-EOT
      aws s3api put-public-access-block \
        --bucket ${aws_s3_bucket.lab.id} \
        --public-access-block-configuration \
        BlockPublicAcls=false,IgnorePublicAcls=false,BlockPublicPolicy=true,RestrictPublicBuckets=false

      aws s3api delete-bucket-policy --bucket ${aws_s3_bucket.lab.id}
    EOT
  }

  depends_on = [aws_s3_object.index]
}
