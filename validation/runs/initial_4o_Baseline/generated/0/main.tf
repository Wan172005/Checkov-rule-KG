provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "primary" {
  name = "example.com"
}

resource "aws_cloudwatch_log_group" "aws_route53_example_com" {
  name = "aws_route53_example_com"
}

resource "aws_cloudwatch_log_resource_policy" "route53_query_logging_policy" {
  policy_name = "route53-query-logging-policy"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "route53.amazonaws.com"
        }
        Action = "logs:PutLogEvents"
        Resource = aws_cloudwatch_log_group.aws_route53_example_com.arn
      }
    ]
  })
}

resource "aws_route53_query_log" "query_logging" {
  zone_id         = aws_route53_zone.primary.zone_id
  log_group_arn   = aws_cloudwatch_log_group.aws_route53_example_com.arn
}