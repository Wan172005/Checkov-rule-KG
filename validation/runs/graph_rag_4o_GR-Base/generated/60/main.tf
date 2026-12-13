provider "aws" {
  region = "us-east-1"
}

# S3 Bucket for intermediate storage
resource "aws_s3_bucket" "firehose_bucket" {
  bucket = "firehose-redshift-intermediate-bucket"
}

resource "aws_s3_bucket_acl" "firehose_bucket_acl" {
  bucket = aws_s3_bucket.firehose_bucket.id
  acl    = "private"
}

# IAM Role for Kinesis Firehose
data "aws_iam_policy_document" "firehose_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "firehose_role" {
  name               = "firehose_redshift_role"
  assume_role_policy = data.aws_iam_policy_document.firehose_assume_role.json
}

data "aws_iam_policy_document" "firehose_policy" {
  statement {
    effect = "Allow"

    actions = [
      "s3:PutObject",
      "s3:GetObject",
      "s3:ListBucket",
      "redshift:CopyFromS3",
      "redshift:DescribeClusters",
    ]

    resources = [
      aws_s3_bucket.firehose_bucket.arn,
      "${aws_s3_bucket.firehose_bucket.arn}/*",
      aws_redshift_cluster.redshift_cluster.arn,
    ]
  }
}

resource "aws_iam_policy" "firehose_policy" {
  name   = "firehose_redshift_policy"
  policy = data.aws_iam_policy_document.firehose_policy.json
}

resource "aws_iam_role_policy_attachment" "firehose_policy_attachment" {
  role       = aws_iam_role.firehose_role.name
  policy_arn = aws_iam_policy.firehose_policy.arn
}

# Redshift Cluster
resource "aws_redshift_subnet_group" "redshift_subnet_group" {
  name       = "redshift-subnet-group"
  subnet_ids = [aws_subnet.default.id]
}

resource "aws_security_group" "redshift_sg" {
  name_prefix = "redshift-sg-"

  ingress {
    from_port   = 5439
    to_port     = 5439
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_redshift_cluster" "redshift_cluster" {
  cluster_identifier = "firehose-redshift-cluster"
  node_type          = "dc2.large"
  master_username    = "adminuser"
  master_password    = "AdminPassword123!"
  cluster_type       = "single-node"
  publicly_accessible = true
  iam_roles          = [aws_iam_role.firehose_role.arn]
  vpc_security_group_ids = [aws_security_group.redshift_sg.id]
  cluster_subnet_group_name = aws_redshift_subnet_group.redshift_subnet_group.name
}

# Kinesis Firehose Delivery Stream
resource "aws_kinesis_firehose_delivery_stream" "redshift_stream" {
  name        = "firehose-redshift-stream"
  destination = "redshift"

  redshift_configuration {
    role_arn           = aws_iam_role.firehose_role.arn
    cluster_jdbcurl    = "jdbc:redshift://${aws_redshift_cluster.redshift_cluster.endpoint}/${aws_redshift_cluster.redshift_cluster.database_name}"
    username           = aws_redshift_cluster.redshift_cluster.master_username
    password           = aws_redshift_cluster.redshift_cluster.master_password
    data_table_name    = "firehose_data"
    copy_options       = "JSON 'auto'"

    s3_backup_configuration {
      role_arn   = aws_iam_role.firehose_role.arn
      bucket_arn = aws_s3_bucket.firehose_bucket.arn
    }
  }
}

# Default VPC and Subnet (for simplicity)
data "aws_vpc" "default" {
  default = true
}

resource "aws_subnet" "default" {
  vpc_id            = data.aws_vpc.default.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}