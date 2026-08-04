# ═══════════════════════════════════════════════════════════════
# BROKEN LAB — S3 Lab 06: Replication
# ─────────────────────────────────────
# INTENTIONALLY BROKEN — the replication rule filters on prefix
# "archive/", but the object is uploaded to the bucket root,
# so it never matches and never replicates.
# ═══════════════════════════════════════════════════════════════

data "aws_caller_identity" "current" {}

# ── Destination Bucket ────────────────────────────────────────
resource "aws_s3_bucket" "destination" {
  bucket = "brokenlabs-s3-lab-06-dst-${data.aws_caller_identity.current.account_id}"
}

resource "aws_s3_bucket_versioning" "destination" {
  bucket = aws_s3_bucket.destination.id
  versioning_configuration { status = "Enabled" }
}

# ── Replication IAM Role ──────────────────────────────────────

resource "aws_iam_role" "replication" {
  name = "s3-labs-lab-06-replication-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "sts:AssumeRole"
      Principal = { Service = "s3.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "replication" {
  name = "s3-labs-lab-06-replication-policy"
  role = aws_iam_role.replication.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:GetReplicationConfiguration", "s3:ListBucket"]
        Resource = [aws_s3_bucket.source.arn]
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObjectVersionForReplication",
          "s3:GetObjectVersionAcl",
          "s3:GetObjectVersionTagging"
        ]
        Resource = ["${aws_s3_bucket.source.arn}/*"]
      },
      {
        Effect = "Allow"
        Action = ["s3:ReplicateObject", "s3:ReplicateDelete", "s3:ReplicateTags"]
        Resource = ["${aws_s3_bucket.destination.arn}/*"]
      }
    ]
  })
}

# ── Source Bucket ──────────────────────────────────────────────

resource "aws_s3_bucket" "source" {
  bucket = "brokenlabs-s3-lab-06-src-${data.aws_caller_identity.current.account_id}"
}

resource "aws_s3_bucket_versioning" "source" {
  bucket = aws_s3_bucket.source.id
  versioning_configuration { status = "Enabled" }
}

# ── Replication Configuration — filters on "archive/" prefix ──

resource "aws_s3_bucket_replication_configuration" "lab" {
  role   = aws_iam_role.replication.arn
  bucket = aws_s3_bucket.source.id

  rule {
    id       = "ReplicateArchive"
    priority = 1
    status   = "Enabled"

    filter {
      prefix = "archive/"    # Only objects under archive/ are replicated
    }

    destination {
      bucket = aws_s3_bucket.destination.arn
    }

    delete_marker_replication { status = "Disabled" }
  }

  depends_on = [aws_s3_bucket_versioning.source, aws_s3_bucket_versioning.destination]
}

# ⚠️ BUG: uploaded to the bucket ROOT — "index.html" does NOT start
# with "archive/", so the replication filter never matches this object.
resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.source.id
  key          = "index.html"
  content_type = "text/html"
  content = <<-HTML
    <!DOCTYPE html>
    <html><head><title>AWS Broken Labs</title></head>
    <body><h1>Lab 06 &mdash; S3 Replication</h1>
    <p>This object was uploaded outside the replication filter prefix.</p>
    </body></html>
  HTML

  depends_on = [aws_s3_bucket_replication_configuration.lab]
}
