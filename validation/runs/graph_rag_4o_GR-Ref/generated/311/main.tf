provider "aws" {
  region = "us-east-1"
}

# IAM Role for Lambda Execution
data "aws_iam_policy_document" "lambda_assume_role_policy" {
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
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role_policy.json

  tags = {
    Environment = "production"
  }
}

resource "aws_iam_role_policy_attachment" "lambda_logging_policy" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# CloudWatch Log Group for Lambda Logs
resource "aws_cloudwatch_log_group" "lambda_log_group" {
  name = "/aws/lambda/daily_lambda_function"

  retention_in_days = 14

  tags = {
    Environment = "production"
  }
}

# Lambda Function
data "archive_file" "lambda_code" {
  type        = "zip"
  source_file = "lambda_function.js" # Replace with your actual Lambda code file
  output_path = "lambda_function_payload.zip"
}

resource "aws_lambda_function" "daily_lambda_function" {
  filename         = data.archive_file.lambda_code.output_path
  function_name    = "daily_lambda_function"
  role             = aws_iam_role.lambda_execution_role.arn
  handler          = "index.handler" # Replace with your actual handler
  runtime          = "nodejs18.x"
  source_code_hash = data.archive_file.lambda_code.output_base64sha256
  timeout          = 10

  environment {
    variables = {
      ENV = "production"
    }
  }

  tags = {
    Environment = "production"
  }
}

# EventBridge Rule for Daily Schedule
resource "aws_cloudwatch_event_rule" "daily_schedule" {
  name                = "daily_schedule_rule"
  description         = "Trigger Lambda function daily at 7 UTC"
  schedule_expression = "cron(0 7 * * ? *)"

  tags = {
    Environment = "production"
  }
}

# EventBridge Target to Link Rule to Lambda
resource "aws_cloudwatch_event_target" "lambda_target" {
  rule      = aws_cloudwatch_event_rule.daily_schedule.name
  target_id = "daily_lambda_target"
  arn       = aws_lambda_function.daily_lambda_function.arn
}

# Grant EventBridge Permission to Invoke Lambda
resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.daily_lambda_function.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.daily_schedule.arn
}