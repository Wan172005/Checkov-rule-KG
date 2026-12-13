provider "aws" {
  region = "us-east-1"
}

# IAM Role for Lambda Function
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
  name        = "lambda_execution_policy"
  description = "Policy for Lambda execution"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_execution_policy_attachment" {
  policy_arn = aws_iam_policy.lambda_execution_policy.arn
  role       = aws_iam_role.lambda_execution_role.name
}

# Lambda Function
resource "aws_lambda_function" "example_lambda" {
  filename         = "example_lambda.zip" # Ensure this file is uploaded to the same directory as Terraform
  function_name    = "example_lambda_function"
  role             = aws_iam_role.lambda_execution_role.arn
  handler          = "exports.handler"
  runtime          = "nodejs20.x"
  timeout          = 10
  source_code_hash = filebase64sha256("example_lambda.zip")
}

# EventBridge Rule for Scheduling
resource "aws_cloudwatch_event_rule" "lambda_schedule" {
  name        = "lambda_schedule_rule"
  description = "EventBridge rule to invoke Lambda every 15 minutes"
  schedule_expression = "rate(15 minutes)"
}

# EventBridge Target to Link Rule to Lambda
resource "aws_cloudwatch_event_target" "lambda_target" {
  rule      = aws_cloudwatch_event_rule.lambda_schedule.name
  target_id = "lambda_target"
  arn       = aws_lambda_function.example_lambda.arn
}

# Lambda Permission for EventBridge Invocation
resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.example_lambda.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.lambda_schedule.arn
}