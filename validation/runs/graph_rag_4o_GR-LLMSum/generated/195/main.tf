# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# Create an IAM User
resource "aws_iam_user" "elasticache_user" {
  name = "elasticache-iam-user"
  path = "/"
  tags = {
    Environment = "Production"
  }
}

# Attach a Policy to the IAM User for ElastiCache Access
data "aws_iam_policy_document" "elasticache_access" {
  statement {
    effect = "Allow"
    actions = [
      "elasticache:Connect",
      "elasticache:DescribeUsers",
      "elasticache:ListTagsForResource"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_user_policy" "elasticache_access" {
  name   = "elasticache-access-policy"
  user   = aws_iam_user.elasticache_user.name
  policy = data.aws_iam_policy_document.elasticache_access.json
}

# Create an ElastiCache User with IAM Authentication
resource "aws_elasticache_user" "elasticache_user" {
  user_id       = "elasticache-user-id"
  user_name     = "elasticache-user"
  access_string = "on ~* +@all"
  engine        = "redis"

  authentication_mode {
    type = "iam"
  }
}