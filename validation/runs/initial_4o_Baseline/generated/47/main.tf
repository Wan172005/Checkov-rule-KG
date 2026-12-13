terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 3.0"
    }
  }

  required_version = ">= 0.12"
}

provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "lex_bot_role" {
  name               = "lex_bot_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Principal = {
          Service = "lex.amazonaws.com"
        },
        Effect = "Allow",
        Sid    = ",
      },
    ],
  })
}

resource "aws_iam_policy" "lex_bot_policy" {
  name        = "lex_bot_policy"
  description = "IAM policy for AWS Lex bot"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "polly:SynthesizeSpeech",
          "comprehend:*"
        ],
        Effect   = "Allow",
        Resource = "*",
      },
      {
        Action = "logs:*",
        Effect   = "Allow",
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lex_bot_policy_attachment" {
  policy_arn = aws_iam_policy.lex_bot_policy.arn
  role       = aws_iam_role.lex_bot_role.name
}

resource "aws_lex_bot" "pizza_order_bot" {
  name                = "PizzaOrderBot"
  description         = "A bot to order pizzas"
  voice_id            = "Joanna"
  locale              = "en-US"
  child_directives    = []
  clarification_prompt {
    max_attempts = 2
    messages {
      content = "I'm sorry, I didn't understand that. Can you please repeat?"
      content_type = "PlainText"
    }
  }
  abort_statement {
    messages {
      content = "I'm sorry, I couldn't process your request."
      content_type = "PlainText"
    }
  }

  intent {
    name = "OrderPizza"
    samples = [
      "I would like to order a pizza",
      "Can I get a pizza?",
      "I want to order a pizza",
    ]
  }

  intent {
    name = "GetPizzaInfo"
    samples = [
      "Tell me about different pizzas",
      "What types of pizzas do you have?",
      "What are the pizza options?",
    ]
  }

  intent {
    name = "CancelOrder"
    samples = [
      "Cancel my pizza order",
      "I want to cancel my order",
      "Please cancel my pizza",
    ]
  }

  intent {
    name = "TrackOrder"
    samples = [
      "Where is my pizza?",
      "Track my pizza order",
      "What's the status of my order?",
    ]
  }
  
  intent {
    name = "ProvideFeedback"
    samples = [
      "I want to give feedback",
      "Here's some feedback",
      "I'd like to provide some feedback",
    ]
  }

  depends_on = [aws_iam_role_policy_attachment.lex_bot_policy_attachment]
}