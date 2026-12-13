provider "aws" {
  alias  = "us-east-1"
  region = "us-east-1"
}

# Create the Route 53 hosted zone named "primary"
resource "aws_route53_zone" "primary" {
  name = "primary"
}

# Create the CloudWatch log group named "aws_route53_example_com"
resource "aws_cloudwatch_log_group" "aws_route53_example_com" {
  provider = aws.us-east-1

  name              = "/aws/route53/aws_route53_example_com"
  retention_in_days = 30
}

# Define the IAM policy document for Route 53 query logging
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

# Create the CloudWatch log resource policy named "route53-query-logging-policy"
resource "aws_cloudwatch_log_resource_policy" "route53_query_logging_policy" {
  provider = aws.us-east-1

  policy_document = data.aws_iam_policy_document.route53_query_logging_policy.json
  policy_name     = "route53-query-logging-policy"
}

# Configure the Route 53 query log
resource "aws_route53_query_log" "primary" {
  depends_on = [aws_cloudwatch_log_resource_policy.route53_query_logging_policy]

  cloudwatch_log_group_arn = aws_cloudwatch_log_group.aws_route53_example_com.arn
  zone_id                  = aws_route53_zone.primary.zone_id
}