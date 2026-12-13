provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for intermediate storage
resource "aws_s3_bucket" "firehose_bucket" {
  bucket = "firehose-redshift-bucket-example"

  tags = {
    Name        = "FirehoseBucket"
    Environment = "Production"
  }
}

# Create an IAM role for Firehose
data "aws_iam_policy_document" "firehose_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "firehose_role" {
  name               = "firehose_redshift_role"
  assume_role_policy = data.aws_iam_policy_document.firehose_assume_role_policy.json

  tags = {
    Name = "FirehoseRole"
  }
}

resource "aws_iam_role_policy" "firehose_policy" {
  name   = "firehose_redshift_policy"
  role   = aws_iam_role.firehose_role.id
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
      }
    ]
  })
}

# Create a Redshift cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "tf-redshift-cluster"
  database_name      = "exampledb"
  master_username    = "exampleuser"
  master_password    = "ExamplePass123"
  node_type          = "dc2.large"
  cluster_type       = "single-node"

  tags = {
    Name = "RedshiftCluster"
  }
}

# Create a Kinesis Firehose Delivery Stream
resource "aws_kinesis_firehose_delivery_stream" "firehose_to_redshift" {
  name        = "firehose-to-redshift-stream"
  destination = "redshift"

  redshift_configuration {
    role_arn        = aws_iam_role.firehose_role.arn
    cluster_jdbcurl = "jdbc:redshift://${aws_redshift_cluster.example.endpoint}/${aws_redshift_cluster.example.database_name}"
    username        = aws_redshift_cluster.example.master_username
    password        = aws_redshift_cluster.example.master_password
    data_table_name = "example_table"

    s3_configuration {
      role_arn           = aws_iam_role.firehose_role.arn
      bucket_arn         = aws_s3_bucket.firehose_bucket.arn
      buffering_size     = 5
      buffering_interval = 300
      compression_format = "GZIP"
    }
  }

  tags = {
    Name = "FirehoseToRedshift"
  }
}