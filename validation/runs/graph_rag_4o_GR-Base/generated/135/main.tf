provider "aws" {
  region = "us-east-1"
}

# Create an IAM user
resource "aws_iam_user" "elasticache_manager" {
  name = "elasticache_manager"

  tags = {
    Environment = "Production"
  }
}

# Create an IAM access key for the IAM user
resource "aws_iam_access_key" "elasticache_manager_key" {
  user = aws_iam_user.elasticache_manager.name
}

# Define an IAM policy to allow ElastiCache management
data "aws_iam_policy_document" "elasticache_policy" {
  statement {
    effect = "Allow"

    actions = [
      "elasticache:DescribeUsers",
      "elasticache:CreateUser",
      "elasticache:ModifyUser",
      "elasticache:DeleteUser",
      "elasticache:ListTagsForResource"
    ]

    resources = ["*"]
  }
}

# Attach the policy to the IAM user
resource "aws_iam_user_policy" "elasticache_manager_policy" {
  name   = "elasticache_manager_policy"
  user   = aws_iam_user.elasticache_manager.name
  policy = data.aws_iam_policy_document.elasticache_policy.json
}

# Create an ElastiCache user
resource "aws_elasticache_user" "example_user" {
  user_id       = "exampleUserId"
  user_name     = "exampleUser"
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo"
  engine        = "redis"
  passwords     = ["securePassword123!"]
}

# Output the IAM access key and secret for reference
output "iam_access_key" {
  value = aws_iam_access_key.elasticache_manager_key.id
  sensitive = true
}

output "iam_secret_key" {
  value = aws_iam_access_key.elasticache_manager_key.secret
  sensitive = true
}