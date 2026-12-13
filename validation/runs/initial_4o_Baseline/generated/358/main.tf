provider "aws" {
  region = "us-west-2"
}

resource "aws_lightsail_instance" "my_instance" {
  name              = "my-lightsail-instance"
  availability_zone = "us-west-2a"
  blueprint_id     = "ubuntu_20_04"
  bundle_id        = "nano_2_0"

  tags = [
    {
      key   = "Name"
      value = "MyLightsailInstance"
    },
  ]
}

resource "aws_iam_role" "lightsail_role" {
  name = "lightsailRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "lightsail.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_iam_policy" "lightsail_policy" {
  name        = "LightsailPolicy"
  description = "A policy for Lightsail instance permissions"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "lightsail:AllActions"
        ]
        Resource = "*"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lightsail_attachment" {
  role       = aws_iam_role.lightsail_role.name
  policy_arn = aws_iam_policy.lightsail_policy.arn
}