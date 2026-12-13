provider "aws" {
  region = "us-west-2"
}

resource "aws_efs_file_system" "example" {
  creation_token = "example-efs"
  
  performance_mode = "generalPurpose"

  tags = {
    Name = "example-efs"
  }
}

resource "aws_efs_access_point" "example" {
  file_system_id = aws_efs_file_system.example.id

  posix_user {
    gid = 1001
    uid = 1001
  }

  root_directory {
    creation_info {
      owner_gid   = 1001
      owner_uid   = 1001
      permissions = "750"
    }

    path = "/example"
  }
}

resource "aws_iam_role" "efs_policy_role" {
  name = "EFSAccessPolicyRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "elasticfilesystem.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_iam_policy" "efs_policy" {
  name        = "EFSAccessPolicy"
  description = "Policy to allow access to the EFS"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "elasticfilesystem:DescribeFileSystems",
          "elasticfilesystem:CreateAccessPoint",
          "elasticfilesystem:DeleteAccessPoint",
          "elasticfilesystem:DescribeAccessPoints"
        ]
        Resource = "*"
      },
    ]
  })
}

resource "aws_iam_policy_attachment" "efs_policy_attachment" {
  name       = "efs-access-attachment"
  policy_arn = aws_iam_policy.efs_policy.arn
  roles      = [aws_iam_role.efs_policy_role.name]
}