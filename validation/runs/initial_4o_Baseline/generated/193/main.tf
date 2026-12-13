provider "aws" {
  region = "us-west-2"
}

resource "aws_elasticache_cluster" "redis_cache" {
  cluster_id           = "my-redis-cluster"
  engine              = "redis"
  node_type           = "cache.t2.micro"
  number_of_nodes     = 1

  parameter_group_name = "default.redis5.0"

  tags = {
    Name = "MyRedisCache"
  }
}

resource "aws_iam_role" "cache_access_role" {
  name = "cache-access-role"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "elasticache.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_policy" "cache_access_policy" {
  name        = "cache-access-policy"
  description = "A policy to allow access to Redis cache"

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "elasticache:DescribeCacheClusters",
        "elasticache:DescribeCacheParameters",
        "elasticache:ListAllowedNodeTypeFamilies"
      ],
      "Resource": "*"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "cache_policy_attachment" {
  role       = aws_iam_role.cache_access_role.name
  policy_arn = aws_iam_policy.cache_access_policy.arn
}