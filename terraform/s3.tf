# Random ID for unique S3 bucket naming
resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# S3 Bucket for backups
resource "aws_s3_bucket" "backup" {
  bucket        = "${var.backup_bucket_prefix}-${random_id.bucket_suffix.hex}"
  force_destroy = true # Essential for easy demo teardown

  tags = {
    Name = "VM-Backup-Bucket"
  }
}

# Block all public access (Security best practice)
resource "aws_s3_bucket_public_access_block" "backup_pab" {
  bucket = aws_s3_bucket.backup.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Enable Server-side Encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "backup_enc" {
  bucket = aws_s3_bucket.backup.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
