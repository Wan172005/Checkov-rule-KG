provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "elasticache_user_role" {
  name = "elasticache_user_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "elasticache.amazonaws.com"
        }
        Effect = "Allow"
        Sid    = "
      }
    ]
  })
}

resource "aws_iam_policy" "elasticache_user_policy" {
  name        = "elasticache_user_policy"
  description = "Policy for ElastiCache user access"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "elasticache:DescribeCacheClusters",
          "elasticache:CreateCacheCluster",
          "elasticache:DeleteCacheCluster",
          "elasticache:ModifyCacheCluster",
          "elasticache:ListTagsForResource"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_elasticache_user_policy" {
  policy_arn = aws_iam_policy.elasticache_user_policy.arn
  role       = aws_iam_role.elasticache_user_role.name
}

output "elasticache_user_role_arn" {
  value = aws_iam_role.elasticache_user_role.arn
}