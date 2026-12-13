provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lex_bot_role" {
  name               = "lex_bot_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Principal = {
        Service = "lex.amazonaws.com"
      }
      Effect = "Allow"
      Sid    = "
    }]
  })
}

resource "aws_iam_policy" "lex_bot_policy" {
  name        = "lex_bot_policy"
  description = "Policy for AWS Lex Bot to access necessary resources"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "polly:SynthesizeSpeech",
        "runtime.lex:GetSession",
        "runtime.lex:DeleteSession",
        "runtime.lex:PostText",
        "runtime.lex:PostContent"
      ]
      Resource = "*"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "attach_lex_bot_policy" {
  policy_arn = aws_iam_policy.lex_bot_policy.arn
  role       = aws_iam_role.lex_bot_role.name
}

resource "aws_lex_bot" "pizza_order_bot" {
  name                                     = "PizzaOrderBot"
  description                              = "A bot for kids to order pizzas"
  locale                                   = "en-US"
  child_directed                           = true
  process_behavior                         = "BUILD"
  bot_locale {
    locale_id                              = "en-US"
    nlu_intent_confidence_threshold        = 0.8
    voice_id                               = "Joanna"
  }

  intent {
    name = "OrderPizza"
    sample_utterances = [
      "I want to order a pizza",
      "Can I get a pizza?",
      "Order a pizza for me",
    ]
    fulfillment_activity {
      type = "ReturnIntent"
    }
  }

  clarification_prompt {
    max_attempts = 2
    messages {
      content_type = "PlainText"
      content      = "I'm sorry, I didn't get that. Can you repeat?"
    }
  }

  idle_session_ttl_in_seconds = 300
}