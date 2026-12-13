provider "aws" {
  region = "us-east-1"
}

# IAM Role for S3 Import
data "aws_iam_policy_document" "s3_import_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["rds.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "s3_import_role" {
  name               = "s3-import-role"
  assume_role_policy = data.aws_iam_policy_document.s3_import_assume_role_policy.json
}

resource "aws_iam_role_policy" "s3_import_policy" {
  name   = "s3-import-policy"
  role   = aws_iam_role.s3_import_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = ["s3:GetObject", "s3:ListBucket"]
        Effect   = "Allow"
        Resource = [
          aws_s3_bucket.backup_bucket.arn,
          "${aws_s3_bucket.backup_bucket.arn}/*"
        ]
      }
    ]
  })
}

# S3 Bucket for Backup
resource "aws_s3_bucket" "backup_bucket" {
  bucket = "my-database-backup-bucket"

  tags = {
    Name        = "BackupBucket"
    Environment = "Production"
  }
}

# S3 Object for Backup File
resource "aws_s3_object" "backup_file" {
  bucket = aws_s3_bucket.backup_bucket.id
  key    = "database-backup.sql"
  source = "path/to/local/database-backup.sql"
}

# RDS Database Instance Restored from S3
resource "aws_db_instance" "restored_db" {
  instance_class = "db.t3.micro"
  engine         = "mysql"
  engine_version = "8.0"
  username       = "admin"
  password       = "securepassword"
  db_name        = "restored_database"

  s3_import {
    bucket_name         = aws_s3_bucket.backup_bucket.bucket
    ingestion_role      = aws_iam_role.s3_import_role.arn
    source_engine       = "mysql"
    source_engine_version = "8.0"
  }

  skip_final_snapshot = true
  publicly_accessible = false
  storage_encrypted   = true
  allocated_storage   = 20
}