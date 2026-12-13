provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store the backup data
resource "aws_s3_bucket" "backup_bucket" {
  bucket = "my-database-backup-bucket"
  acl    = "private"
}

# Upload the backup file to the S3 bucket
resource "aws_s3_object" "backup_file" {
  bucket = aws_s3_bucket.backup_bucket.id
  key    = "database-backup.sql"
  source = "path/to/local/database-backup.sql" # Replace with the actual path to your backup file
}

# Create an IAM role for RDS to access the S3 bucket
resource "aws_iam_role" "rds_s3_access_role" {
  name = "rds-s3-access-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "rds.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a policy to the IAM role to allow access to the S3 bucket
resource "aws_iam_policy" "rds_s3_access_policy" {
  name        = "rds-s3-access-policy"
  description = "Policy to allow RDS access to S3 bucket for database restore"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ],
        Effect   = "Allow",
        Resource = [
          aws_s3_bucket.backup_bucket.arn,
          "${aws_s3_bucket.backup_bucket.arn}/*"
        ]
      }
    ]
  })
}

# Attach the policy to the IAM role
resource "aws_iam_role_policy_attachment" "rds_s3_access_attachment" {
  role       = aws_iam_role.rds_s3_access_role.name
  policy_arn = aws_iam_policy.rds_s3_access_policy.arn
}

# Create an RDS instance and restore from the S3 bucket
resource "aws_db_instance" "restored_db" {
  allocated_storage    = 20
  db_name              = "restored_database"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = "securepassword123"
  parameter_group_name = "default.mysql8.0"
  skip_final_snapshot  = true

  s3_import {
    bucket_name         = aws_s3_bucket.backup_bucket.bucket
    ingestion_role      = aws_iam_role.rds_s3_access_role.arn
    source_engine       = "mysql"
    source_engine_version = "8.0"
    bucket_prefix       = "" # Optional, specify if the backup file is in a subdirectory
  }
}