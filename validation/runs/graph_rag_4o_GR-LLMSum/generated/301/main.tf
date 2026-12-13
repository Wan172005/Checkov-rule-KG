provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store CodeBuild output
resource "aws_s3_bucket" "codebuild_output" {
  bucket = "codebuild-output-bucket"
  acl    = "private"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

# Create a subnet within the VPC
resource "aws_subnet" "main" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.0.0/24"
  map_public_ip_on_launch = false
}

# Create a security group with no ingress or egress rules
resource "aws_security_group" "no_internet" {
  name        = "no-internet-access"
  description = "Security group with no ingress or egress rules"
  vpc_id      = aws_vpc.main.id

  # No ingress rules
  ingress {}

  # No egress rules
  egress {}
}

# IAM Role for CodeBuild
data "aws_iam_policy_document" "codebuild_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["codebuild.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "codebuild_role" {
  name               = "codebuild-service-role"
  assume_role_policy = data.aws_iam_policy_document.codebuild_assume_role.json
}

data "aws_iam_policy_document" "codebuild_policy" {
  statement {
    effect = "Allow"

    actions = [
      "s3:PutObject",
      "s3:GetObject",
      "s3:GetBucketLocation",
    ]

    resources = [
      aws_s3_bucket.codebuild_output.arn,
      "${aws_s3_bucket.codebuild_output.arn}/*",
    ]
  }

  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]

    resources = ["*"]
  }

  statement {
    effect = "Allow"

    actions = [
      "ec2:CreateNetworkInterface",
      "ec2:DescribeNetworkInterfaces",
      "ec2:DeleteNetworkInterface",
      "ec2:DescribeSubnets",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeVpcs",
    ]

    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "codebuild_policy" {
  role   = aws_iam_role.codebuild_role.id
  policy = data.aws_iam_policy_document.codebuild_policy.json
}

# Create a CodeBuild project
resource "aws_codebuild_project" "codebuild_project" {
  name          = "student-codebuild-project"
  description   = "CodeBuild project to build and store student code output"
  service_role  = aws_iam_role.codebuild_role.arn

  # Artifacts configuration
  artifacts {
    type     = "S3"
    location = aws_s3_bucket.codebuild_output.bucket
  }

  # Environment configuration
  environment {
    compute_type = "BUILD_GENERAL1_SMALL"
    image        = "alpine"
    type         = "LINUX_CONTAINER"
  }

  # Source configuration
  source {
    type            = "GITHUB"
    location        = "https://github.com/source-location"
    git_clone_depth = 1
  }

  # VPC configuration
  vpc_config {
    vpc_id = aws_vpc.main.id

    subnets = [
      aws_subnet.main.id,
    ]

    security_group_ids = [
      aws_security_group.no_internet.id,
    ]
  }
}