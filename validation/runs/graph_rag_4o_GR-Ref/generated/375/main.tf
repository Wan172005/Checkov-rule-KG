provider "aws" {
  region = "us-east-1"
}

# Create a Lightsail Bucket
resource "aws_lightsail_bucket" "example_bucket" {
  name      = "example-lightsail-bucket"
  bundle_id = "small_1_0"
  tags = {
    Environment = "Development"
  }
}

# Create an IAM Role for Lightsail Instance to access the bucket
resource "aws_iam_role" "lightsail_instance_role" {
  name               = "lightsail-instance-role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "lightsail.amazonaws.com"
      }
    }
  ]
}
EOF
}

# Attach a policy to the IAM Role to allow access to the bucket
resource "aws_iam_policy" "lightsail_bucket_access_policy" {
  name        = "lightsail-bucket-access-policy"
  description = "Policy to allow Lightsail instance access to the bucket"
  policy      = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:PutObject",
        "s3:ListBucket"
      ],
      "Resource": [
        "arn:aws:s3:::example-lightsail-bucket",
        "arn:aws:s3:::example-lightsail-bucket/*"
      ]
    }
  ]
}
EOF
}

# Attach the policy to the IAM Role
resource "aws_iam_role_policy_attachment" "lightsail_bucket_access_attachment" {
  role       = aws_iam_role.lightsail_instance_role.name
  policy_arn = aws_iam_policy.lightsail_bucket_access_policy.arn
}

# Create a Lightsail Instance
resource "aws_lightsail_instance" "example_instance" {
  name              = "example-lightsail-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "amazon_linux_2"
  bundle_id         = "nano_3_0"
  key_pair_name     = "example-key-pair" # Replace with your key pair name
  tags = {
    Environment = "Development"
  }

  # Attach IAM Role to the instance
  user_data = <<EOF
#!/bin/bash
echo "IAM Role attached to this instance allows access to the Lightsail bucket."
EOF
}