provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "backup_bucket" {
  bucket = "my-backup-bucket"
  acl    = "private"

  tags = {
    Name        = "BackupBucket"
    Environment = "Production"
  }
}

resource "aws_iam_role" "rds_s3_ingestion_role" {
  name = "rds-s3-ingestion-role"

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

resource "aws_iam_policy" "rds_s3_ingestion_policy" {
  name        = "rds-s3-ingestion-policy"
  description = "Policy to allow RDS to access S3 bucket for data ingestion"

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

resource "aws_iam_role_policy_attachment" "rds_s3_ingestion_attachment" {
  role       = aws_iam_role.rds_s3_ingestion_role.name
  policy_arn = aws_iam_policy.rds_s3_ingestion_policy.arn
}

resource "aws_db_instance" "db" {
  identifier              = "my-restored-db"
  engine                  = "mysql"
  engine_version          = "5.6"
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  storage_type            = "gp2"
  skip_final_snapshot     = true
  storage_encrypted       = true
  publicly_accessible     = false

  s3_import {
    source_engine         = "mysql"
    source_engine_version = "5.6"
    bucket_name           = aws_s3_bucket.backup_bucket.bucket
    bucket_prefix         = "backups"
    ingestion_role        = aws_iam_role.rds_s3_ingestion_role.arn
  }

  tags = {
    Name        = "RestoredDatabase"
    Environment = "Production"
  }
}