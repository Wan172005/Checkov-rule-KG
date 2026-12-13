provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store the database backup
resource "aws_s3_bucket" "db_backup_bucket" {
  bucket = "db-backup-bucket-example"
  acl    = "private"
}

# Upload the database backup file to the S3 bucket
resource "aws_s3_object" "db_backup_file" {
  bucket = aws_s3_bucket.db_backup_bucket.id
  key    = "db-backup.sql"
  source = "path/to/your/db-backup.sql" # Replace with the actual path to your backup file
}

# Create an IAM role for RDS to access the S3 bucket
resource "aws_iam_role" "rds_s3_access_role" {
  name = "rds-s3-access-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "rds.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a policy to the IAM role to allow access to the S3 bucket
resource "aws_iam_role_policy" "rds_s3_access_policy" {
  name   = "rds-s3-access-policy"
  role   = aws_iam_role.rds_s3_access_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = [
          aws_s3_bucket.db_backup_bucket.arn,
          "${aws_s3_bucket.db_backup_bucket.arn}/*"
        ]
      }
    ]
  })
}

# Create an RDS instance and restore from the S3 backup
resource "aws_db_instance" "restored_db" {
  allocated_storage    = 20
  db_name              = "restored_db"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = "password123" # Replace with a secure password
  skip_final_snapshot  = true

  # S3 Import block to restore the database
  s3_import {
    bucket_name         = aws_s3_bucket.db_backup_bucket.bucket
    bucket_prefix       = "" # No prefix in this case
    ingestion_role      = aws_iam_role.rds_s3_access_role.arn
    source_engine       = "mysql"
    source_engine_version = "8.0"
  }
}