# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the desired AWS region
}

# IAM Role for Lambda Execution
data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "lambda_execution_role" {
  name               = "lambda_execution_role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

resource "aws_iam_policy" "lambda_execution_policy" {
  name = "lambda_execution_policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
        Effect   = "Allow"
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Action   = ["xray:PutTraceSegments", "xray:PutTelemetryRecords"]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_execution_policy_attachment" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = aws_iam_policy.lambda_execution_policy.arn
}

# AWS Lambda Function
resource "aws_lambda_function" "cron_lambda" {
  function_name = "cron-lambda-function"
  filename      = "./supplement/lambda_func.zip"
  handler       = "lambda_func.lambda_handler"
  runtime       = "python3.12"
  role          = aws_iam_role.lambda_execution_role.arn

  timeout = 30

  tags = {
    Environment = "Production"
  }
}

# AWS EventBridge Event Rule
resource "aws_cloudwatch_event_rule" "cron_event_rule" {
  name               = "cron"
  schedule_expression = "cron(0 7 * * ? *)" # Everyday at 7 UTC

  tags = {
    Environment = "Production"
  }
}

# AWS EventBridge Event Target
resource "aws_cloudwatch_event_target" "cron_event_target" {
  rule      = aws_cloudwatch_event_rule.cron_event_rule.name
  target_id = "cron-lambda-target"
  arn       = aws_lambda_function.cron_lambda.arn
}

# AWS Lambda Permission
resource "aws_lambda_permission" "cron_lambda_permission" {
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.cron_lambda.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.cron_event_rule.arn
}