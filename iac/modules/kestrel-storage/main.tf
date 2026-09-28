# Kestrel Freight (FICTIONAL) - one bucket for one kind of record.
# Draft 3: a confidential bucket gets its own customer managed key (D01),
# access logs go to the log archive (D02), versions and uploads expire (D04).
locals {
  confidential = var.classification == "confidential"
  tags = {
    classification = var.classification
    owner          = var.owner
    managed-by     = "opentofu"
  }
}

resource "aws_s3_bucket" "this" {
  bucket = var.name
  tags   = local.tags
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = local.confidential ? "aws:kms" : "AES256"
      kms_master_key_id = local.confidential ? aws_kms_key.this[0].arn : null
    }
    bucket_key_enabled = local.confidential
  }
}

# D01: one key per confidential bucket, held by the cloud's key service and
# never exported, rotated automatically. Who may use it: Section 15, L177.
resource "aws_kms_key" "this" {
  count                   = local.confidential ? 1 : 0
  description             = "Customer managed key for ${var.name}"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  tags                    = merge(local.tags, { owner = "security-team" })
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "SecurityTeamAdministers"
        Effect    = "Allow"
        Principal = { AWS = var.key_admin }
        Action = ["kms:Create*", "kms:Describe*", "kms:Enable*", "kms:List*", "kms:Put*",
          "kms:Update*", "kms:Revoke*", "kms:Disable*", "kms:Get*", "kms:Delete*",
          "kms:TagResource", "kms:UntagResource", "kms:ScheduleKeyDeletion", "kms:CancelKeyDeletion"]
        Resource = "*"
      },
      {
        Sid       = "OwningServiceUses"
        Effect    = "Allow"
        Principal = { AWS = var.key_user }
        Action    = ["kms:Encrypt", "kms:Decrypt", "kms:ReEncrypt*", "kms:GenerateDataKey*", "kms:DescribeKey"]
        Resource  = "*"
      }
    ]
  })
}

# D02: server access logs land in the log archive account's log bucket.
resource "aws_s3_bucket_logging" "this" {
  bucket        = aws_s3_bucket.this.id
  target_bucket = var.log_bucket
  target_prefix = "${var.name}/"
}

# D04: current objects expire when a retention period is set; old versions
# and unfinished uploads always do.
resource "aws_s3_bucket_lifecycle_configuration" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    id     = "retention"
    status = "Enabled"
    filter {}
    dynamic "expiration" {
      for_each = var.expire_days == null ? [] : [var.expire_days]
      content {
        days = expiration.value
      }
    }
    noncurrent_version_expiration {
      noncurrent_days = 90
    }
    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
