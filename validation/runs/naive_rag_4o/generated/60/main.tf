provider "aws" {
  region = "us-east-1"
}

# S3 Bucket for intermediate storage
resource "aws_s3_bucket" "firehose_bucket" {
  bucket = "firehose-redshift-intermediate-bucket"
  acl    = "private"

  tags = {
    Name = "FirehoseIntermediateBucket"
  }
}

# IAM Role for Kinesis Firehose
resource "aws_iam_role" "firehose_role" {
  name = "firehose_delivery_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "firehose.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Policy for Kinesis Firehose Role
resource "aws_iam_policy" "firehose_policy" {
  name        = "firehose_delivery_policy"
  description = "Policy for Kinesis Firehose to access S3 and Redshift"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:PutObject",
          "s3:GetBucketLocation",
          "s3:ListBucket",
          "s3:GetObject"
        ]
        Effect   = "Allow"
        Resource = [
          aws_s3_bucket.firehose_bucket.arn,
          "${aws_s3_bucket.firehose_bucket.arn}/*"
        ]
      },
      {
        Action = [
          "redshift:CopyFromS3",
          "redshift:GetClusterCredentials"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
      {
        Action = "logs:PutLogEvents"
        Effect = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Attach the policy to the role
resource "aws_iam_role_policy_attachment" "firehose_policy_attachment" {
  role       = aws_iam_role.firehose_role.name
  policy_arn = aws_iam_policy.firehose_policy.arn
}

# Kinesis Firehose Delivery Stream
resource "aws_kinesis_firehose_delivery_stream" "firehose_to_redshift" {
  name        = "firehose-to-redshift"
  destination = "redshift"

  redshift_configuration {
    cluster_jdbcurl = "jdbc:redshift://${var.redshift_cluster_endpoint}:${var.redshift_cluster_port}/${var.redshift_database_name}"
    username        = var.redshift_username
    password        = var.redshift_password
    role_arn        = aws_iam_role.firehose_role.arn
    data_table_name = var.redshift_table_name

    s3_backup_configuration {
      role_arn = aws_iam_role.firehose_role.arn
      bucket_arn = aws_s3_bucket.firehose_bucket.arn
      buffer_size = 5
      buffer_interval = 300
    }
  }

  tags = {
    Environment = "Production"
  }
}

# Variables
variable "redshift_cluster_endpoint" {
  description = "The endpoint of the Redshift cluster"
  default     = "redshift-cluster-1.abc123xyz789.us-east-1.redshift.amazonaws.com"
}

variable "redshift_cluster_port" {
  description = "The port of the Redshift cluster"
  default     = 5439
}

variable "redshift_database_name" {
  description = "The name of the Redshift database"
  default     = "mydatabase"
}

variable "redshift_table_name" {
  description = "The name of the Redshift table"
  default     = "mytable"
}

variable "redshift_username" {
  description = "The username for the Redshift cluster"
  default     = "admin"
}

variable "redshift_password" {
  description = "The password for the Redshift cluster"
  default     = "password123"
  sensitive   = true
}