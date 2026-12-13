provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "data_backup" {
  bucket = "my-unique-bucket-name"
  acl    = "private"
}

resource "aws_s3_bucket_object" "database_backup" {
  bucket = aws_s3_bucket.data_backup.bucket
  key    = "db_backup.sql"
  source = "path/to/local/db_backup.sql"
}

resource "aws_db_instance" "my_database" {
  allocated_storage    = 20
  engine             = "mysql"
  engine_version     = "8.0"
  instance_class     = "db.t2.micro"
  db_name            = "mydatabase"
  username           = "admin"
  password           = "password123"
  publicly_accessible = false
  storage_encrypted   = true

  # This S3 bucket policy allows the RDS instance to access the database backup
  snapshot_identifier = aws_db_snapshot.my_database_snapshot.id
}

resource "aws_db_snapshot" "my_database_snapshot" {
  db_instance_identifier = aws_db_instance.my_database.id
  db_snapshot_identifier = "db-backup-snapshot"
}

resource "aws_iam_role" "rds_s3_access" {
  name               = "rds_s3_access_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Principal = {
        Service = "rds.amazonaws.com"
      }
      Effect    = "Allow"
      Sid       = "
    }]
  })
}

resource "aws_iam_policy" "rds_s3_policy" {
  name        = "rds_s3_policy"
  description = "Allows RDS to access S3 bucket"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action   = ["s3:GetObject"]
      Resource = "${aws_s3_bucket.data_backup.arn}/*"
      Effect   = "Allow"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "attach_policy" {
  policy_arn = aws_iam_policy.rds_s3_policy.arn
  role       = aws_iam_role.rds_s3_access.name
}

resource "aws_db_parameter_group" "my_db_parameter_group" {
  name        = "my-db-parameter-group"
  family      = "mysql8.0"
  description = "Custom parameter group for MySQL database"
  
  parameter {
    name  = "init_connect"
    value = "SET NAMES utf8"
  }
}