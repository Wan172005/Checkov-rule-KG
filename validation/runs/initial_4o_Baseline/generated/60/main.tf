provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "firehose_role" {
  name = "firehose_delivery_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "firehose.amazonaws.com"
        }
        Effect = "Allow"
        Sid    = "
      }
    ]
  })
}

resource "aws_iam_policy" "firehose_redshift_policy" {
  name        = "firehose_redshift_policy"
  description = "IAM policy for Kinesis Firehose to access Redshift"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "redshift:CopyFromS3",
          "s3:PutObject",
          "s3:GetObject"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_attachment" {
  policy_arn = aws_iam_policy.firehose_redshift_policy.arn
  role       = aws_iam_role.firehose_role.name
}

resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-cluster"
  database_name     = "dev"
  master_username   = "awsuser"
  master_password   = "Password123"
  node_type         = "dc2.large"
  cluster_type      = "single-node"
}

resource "aws_kinesis_firehose_delivery_stream" "example" {
  name        = "example-firehose"
  destination = "redshift"

  redshift_configuration {
    cluster_jdbc_url = "jdbc:redshift://${aws_redshift_cluster.example.endpoint}:5439/dev"
    copy_command {
      data_format = "CSV"
      separator   = ","
    }
    role_arn = aws_iam_role.firehose_role.arn
    username = "awsuser"
    password = "Password123"
    processing_configuration {
      enabled = false
    }
  }

  depends_on = [aws_redshift_cluster.example, aws_iam_role_policy_attachment.firehose_attachment]
}