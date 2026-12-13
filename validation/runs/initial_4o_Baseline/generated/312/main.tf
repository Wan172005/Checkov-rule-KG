provider "aws" {
  region = "us-east-1"
}

resource "aws_lambda_function" "daily_task" {
  function_name = "daily_task_function"
  runtime       = "python3.9"
  handler       = "lambda_function.lambda_handler"

  source_code_hash = filebase64sha256("lambda_function.zip")

  role = aws_iam_role.lambda_exec.arn

  environment {
    example_key = "example_value"
  }
}

resource "aws_iam_role" "lambda_exec" {
  name = "lambda_exec_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_iam_policy_attachment" "lambda_policy_attachment" {
  name       = "lambda-policy-attachment"
  roles      = [aws_iam_role.lambda_exec.name]
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_cloudwatch_event_rule" "daily_event_rule" {
  name        = "daily_event_rule"
  description = "Daily event rule to trigger Lambda function"
  schedule_expression = "cron(0 7 * * ? *)"  # Runs every day at 7 UTC
}

resource "aws_cloudwatch_event_target" "lambda_target" {
  rule      = aws_cloudwatch_event_rule.daily_event_rule.name
  target_id = "lambda_target"
  arn       = aws_lambda_function.daily_task.arn
}

resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.daily_task.function_name
  principal     = "events.amazonaws.com"

  source_arn = aws_cloudwatch_event_rule.daily_event_rule.arn
}