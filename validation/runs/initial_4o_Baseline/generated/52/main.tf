provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lex_bot_role" {
  name = "lex_bot_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "lex.amazonaws.com"
        }
        Effect = "Allow"
        Sid    = "
      },
    ]
  })
}

resource "aws_lexv2bot" "children_bot" {
  name                    = "ChildrenBot"
  description             = "A bot designed for children"
  role_arn                = aws_iam_role.lex_bot_role.arn
  locale                  = "en_US"
  idle_session_ttl_in_seconds = 300
  bot_timeout_in_seconds  = 5

  bot_alias {
    name    = "ChildrenBotAlias"
    description = "Alias for the Children Bot"
    bot_alias_locale {
      locale_id = "en_US"
      prompter  = "CUSTOM_RESPONSES"
    }
  }

  depends_on = [aws_iam_role.lex_bot_role]
}

resource "aws_iam_policy" "lex_policy" {
  name        = "LexBotPolicy"
  description = "Policy for Lex Bot to access required services"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "polly:DescribeVoices",
          "polly:SynthesizeSpeech",
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "*"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_policy" {
  role       = aws_iam_role.lex_bot_role.name
  policy_arn = aws_iam_policy.lex_policy.arn
}