# IAM Role for App Servers
resource "aws_iam_role" "app_role" {
  name = "demo-app-instance-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "App-Instance-Role"
  }
}

# Attach SSM Managed Policy
resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.app_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# S3 Backup Bucket Access Policy
resource "aws_iam_policy" "s3_backup" {
  name        = "demo-vm-s3-backup-policy"
  description = "Allows App Servers to upload/download backups from S3"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket",
          "s3:DeleteObject"
        ]
        Resource = [
          aws_s3_bucket.backup.arn,
          "${aws_s3_bucket.backup.arn}/*"
        ]
      }
    ]
  })
}

# Attach S3 Backup Policy to Role
resource "aws_iam_role_policy_attachment" "s3_attach" {
  role       = aws_iam_role.app_role.name
  policy_arn = aws_iam_policy.s3_backup.arn
}

# IAM Instance Profile
resource "aws_iam_instance_profile" "app_profile" {
  name = "demo-app-instance-profile"
  role = aws_iam_role.app_role.name
}
