provider "aws" {
  region = "us-west-2"
}

# Create an S3 bucket to store the database snapshot
resource "aws_s3_bucket" "db_backup_bucket" {
  bucket = "my-db-backup-bucket"
  acl    = "private"

  tags = {
    Name        = "db-backup-bucket"
    Environment = "production"
  }
}

# Upload the database snapshot to the S3 bucket
resource "aws_s3_object" "db_backup_file" {
  bucket = aws_s3_bucket.db_backup_bucket.id
  key    = "db-snapshot.sql"
  source = "path/to/local/db-snapshot.sql"

  tags = {
    Name        = "db-backup-file"
    Environment = "production"
  }
}

# IAM Role for RDS to access S3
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

# IAM Policy to allow access to the S3 bucket
resource "aws_iam_policy" "rds_s3_access_policy" {
  name        = "rds-s3-access-policy"
  description = "Policy to allow RDS access to S3 bucket"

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
          aws_s3_bucket.db_backup_bucket.arn,
          "${aws_s3_bucket.db_backup_bucket.arn}/*"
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

# Create the RDS instance restored from the S3 snapshot
resource "aws_db_instance" "restored_db" {
  instance_class       = "db.t3.micro"
  allocated_storage    = 20
  engine               = "mysql"
  engine_version       = "8.0"
  db_name              = "restoreddb"
  username             = "admin"
  password             = "password123"
  snapshot_identifier  = "arn:aws:rds:us-west-2:123456789012:snapshot:db-snapshot-from-s3"
  skip_final_snapshot  = true
  publicly_accessible  = false
  storage_encrypted    = true

  tags = {
    Name        = "restored-db-instance"
    Environment = "production"
  }
}