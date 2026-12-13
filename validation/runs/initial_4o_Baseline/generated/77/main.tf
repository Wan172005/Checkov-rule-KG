provider "aws" {
  region = "us-west-2"
}

resource "aws_kendra_index" "example" {
  name                   = "example-index"
  role_arn              = aws_iam_role.kendra_role.arn
  description           = "Example Kendra Index"
  edition               = "DEVELOPER_EDITION"
  capacity_units {
    query_capacity_units  = 1
    document_capacity_units = 1
  }

  user_group_resolution_configuration {
    user_group_resolution_mode = "SINGLE_AUTHORITY"
    user_group_id_type         = "GROUP_ID"
  }
}

resource "aws_iam_role" "kendra_role" {
  name               = "kendra-index-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "kendra.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_iam_policy" "kendra_policy" {
  name        = "kendra-policy"
  description = "Policy for Kendra Index"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "kendra:CreateIndex",
          "kendra:UpdateIndex",
          "kendra:DeleteIndex",
          "kendra:Query",
          "kendra:BatchPutDocument"
        ]
        Resource = "*"
        Effect   = "Allow"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "kendra_role_policy" {
  policy_arn = aws_iam_policy.kendra_policy.arn
  role       = aws_iam_role.kendra_role.name
}