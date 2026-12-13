provider "aws" {
  region = "us-east-1"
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
        Action   = ["lambda:InvokeFunction"]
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

# Lambda Function
resource "aws_lambda_function" "cron_lambda" {
  function_name = "cron-lambda-function"
  filename      = "./supplement/lambda_func.zip"
  handler       = "lambda_func.lambda_handler"
  runtime       = "python3.12"
  role          = aws_iam_role.lambda_execution_role.arn

  source_code_hash = filebase64sha256("./supplement/lambda_func.zip")

  environment {
    variables = {
      ENV = "production"
    }
  }
}

# EventBridge Rule
resource "aws_cloudwatch_event_rule" "cron_event_rule" {
  name                = "cron"
  schedule_expression = "cron(0 7 * * ? *)"
  description         = "EventBridge rule to trigger Lambda function every day at 7 UTC"
}

# EventBridge Target
resource "aws_cloudwatch_event_target" "cron_event_target" {
  rule      = aws_cloudwatch_event_rule.cron_event_rule.name
  target_id = "cron-lambda-target"
  arn       = aws_lambda_function.cron_lambda.arn
}

# Lambda Permission for EventBridge
resource "aws_lambda_permission" "cron_lambda_permission" {
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.cron_lambda.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.cron_event_rule.arn
}