provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "elasticache_role" {
  name               = "elasticache-access-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "elasticache.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_policy" "elasticache_policy" {
  name        = "ElasticacheUserPolicy"
  description = "A policy to allow access to ElastiCache"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "elasticache:DescribeCacheClusters",
          "elasticache:CreateCacheCluster",
          "elasticache:DeleteCacheCluster",
          "elasticache:ModifyCacheCluster"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "elasticache_policy_attachment" {
  role       = aws_iam_role.elasticache_role.name
  policy_arn = aws_iam_policy.elasticache_policy.arn
}

output "elasticache_role_arn" {
  value = aws_iam_role.elasticache_role.arn
}