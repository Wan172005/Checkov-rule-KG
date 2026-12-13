provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for load balancer logs
resource "aws_s3_bucket" "lb_logs" {
  bucket = "video-streaming-lb-logs"

  tags = {
    Name        = "LB Logs Bucket"
    Environment = "Production"
  }
}

# Create an IAM role for the load balancer to write logs to the S3 bucket
resource "aws_iam_role" "lb_logging_role" {
  name = "lb-logging-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "elasticloadbalancing.amazonaws.com"
        }
      },
    ]
  })
}

# Attach a policy to the IAM role to allow writing logs to the S3 bucket
resource "aws_iam_policy" "lb_logging_policy" {
  name = "lb-logging-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = ["s3:PutObject", "s3:PutObjectAcl"]
        Effect   = "Allow"
        Resource = "${aws_s3_bucket.lb_logs.arn}/*"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lb_logging_attachment" {
  role       = aws_iam_role.lb_logging_role.name
  policy_arn = aws_iam_policy.lb_logging_policy.arn
}

# Create a security group for the load balancer
resource "aws_security_group" "lb_sg" {
  name        = "lb-security-group"
  description = "Allow HTTP and HTTPS traffic to the load balancer"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "LB Security Group"
  }
}

# Create an application load balancer
resource "aws_lb" "video_streaming_lb" {
  name               = "video-streaming-lb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.lb_sg.id]
  subnets            = data.aws_subnet.public.ids

  enable_deletion_protection = true

  access_logs {
    bucket  = aws_s3_bucket.lb_logs.id
    prefix  = "video-streaming-lb"
    enabled = true
  }

  tags = {
    Environment = "Production"
  }
}

# Create a Kinesis Video Stream for video streaming
resource "aws_kinesis_video_stream" "video_stream" {
  name                    = "video-streaming-site"
  data_retention_in_hours = 24
  media_type              = "video/h264"

  tags = {
    Name        = "Video Streaming Site"
    Environment = "Production"
  }
}

# Data sources for existing VPC and subnets
data "aws_vpc" "default" {
  default = true
}

data "aws_subnet" "public" {
  filter {
    name   = "tag:Environment"
    values = ["Public"]
  }
}