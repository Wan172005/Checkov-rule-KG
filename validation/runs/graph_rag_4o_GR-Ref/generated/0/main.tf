# Provider Configuration
provider "aws" {
  alias  = "us-east-1"
  region = "us-east-1"
}

provider "aws" {
  region = "us-west-2"
}

# Route 53 Hosted Zone
resource "aws_route53_zone" "primary" {
  name = "primary.com"
}

# CloudWatch Log Group
resource "aws_cloudwatch_log_group" "aws_route53_example_com" {
  provider = aws.us-east-1

  name              = "/aws/route53/${aws_route53_zone.primary.name}"
  retention_in_days = 30
}

# IAM Policy Document for CloudWatch Log Resource Policy
data "aws_iam_policy_document" "route53_query_logging_policy" {
  statement {
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]

    resources = ["arn:aws:logs:*:*:log-group:/aws/route53/*"]

    principals {
      identifiers = ["route53.amazonaws.com"]
      type        = "Service"
    }
  }
}

# CloudWatch Log Resource Policy
resource "aws_cloudwatch_log_resource_policy" "route53_query_logging_policy" {
  provider        = aws.us-east-1
  policy_document = data.aws_iam_policy_document.route53_query_logging_policy.json
  policy_name     = "route53-query-logging-policy"
}

# Route 53 Query Log
resource "aws_route53_query_log" "primary" {
  depends_on = [aws_cloudwatch_log_resource_policy.route53_query_logging_policy]

  cloudwatch_log_group_arn = aws_cloudwatch_log_group.aws_route53_example_com.arn
  zone_id                  = aws_route53_zone.primary.zone_id
}