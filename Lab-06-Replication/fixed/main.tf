# ═══════════════════════════════════════════════════════════════
# FIXED LAB — S3 Lab 06: Replication
# ─────────────────────────────────────
# Fix applied: the object is now uploaded under the "archive/"
# prefix, matching the replication rule's filter, so it replicates
# to the destination bucket normally.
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
    Statement = [
      {
        Effect = "Allow",
        Action = "sts:AssumeRole",
        Principal = { Service = "s3.amazonaws.com" }
      }
    ]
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

resource "aws_s3_bucket_replication_configuration" "lab" {
  role   = aws_iam_role.replication.arn
  bucket = aws_s3_bucket.source.id

  rule {
    id       = "ReplicateArchive"
    priority = 1
    status   = "Enabled"

    filter {
      prefix = "archive/"
    }

    destination {
      bucket = aws_s3_bucket.destination.arn
    }

    delete_marker_replication { status = "Disabled" }
  }

  depends_on = [aws_s3_bucket_versioning.source, aws_s3_bucket_versioning.destination]
}

# ✅ THE FIX: uploaded under "archive/" — matches the filter, replicates normally.
resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.source.id
  key          = "archive/index.html"
  content_type = "text/html"
  content = <<-HTML
    <!DOCTYPE html>
    <html><head><title>AWS Broken Labs</title></head>
    <body><h1>Lab 06 Fixed! &mdash; S3 Replication</h1>
    <p>This object matches the replication filter and now replicates.</p>
    </body></html>
  HTML

  depends_on = [aws_s3_bucket_replication_configuration.lab]
}
