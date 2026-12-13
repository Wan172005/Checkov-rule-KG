provider "aws" {
  region = "us-east-1"
}

# IAM Role for Lambda
data "aws_iam_policy_document" "assume_role" {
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
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

resource "aws_iam_policy" "lambda_policy" {
  name        = "lambda_policy"
  description = "Policy for Lambda execution"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"],
        Effect   = "Allow",
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_policy_attachment" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

# Lambda Function
resource "aws_lambda_function" "example_lambda" {
  function_name = "example_lambda_function"
  filename      = "example_function.zip" # Ensure this file is uploaded to the working directory
  handler       = "exports.handler"
  runtime       = "nodejs20.x"
  role          = aws_iam_role.lambda_execution_role.arn
  memory_size   = 128
  timeout       = 10
}

# EventBridge Rule for Scheduling
resource "aws_cloudwatch_event_rule" "every_15_minutes" {
  name        = "invoke_lambda_every_15_minutes"
  description = "Triggers the Lambda function every 15 minutes"
  schedule_expression = "cron(0/15 * * * ? *)" # Every 15 minutes
}

# EventBridge Target
resource "aws_cloudwatch_event_target" "lambda_target" {
  rule      = aws_cloudwatch_event_rule.every_15_minutes.name
  target_id = "lambda_target"
  arn       = aws_lambda_function.example_lambda.arn
}

# Lambda Permission for EventBridge
resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.example_lambda.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.every_15_minutes.arn
}