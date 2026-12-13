provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lex_bot_role" {
  name               = "LexBotRole"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "lex.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      }
    ]
  })
}

resource "aws_iam_role_policy" "lex_bot_policy" {
  name   = "LexBotPolicy"
  role   = aws_iam_role.lex_bot_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = "logs:CreateLogGroup"
        Resource = "*"
        Effect   = "Allow"
      },
      {
        Action   = "logs:CreateLogStream"
        Resource = "*"
        Effect   = "Allow"
      },
      {
        Action   = "logs:PutLogEvents"
        Resource = "*"
        Effect   = "Allow"
      }
    ]
  })
}

resource "aws_lex_bot" "pizza_order_bot" {
  name                = "PizzaOrderBot"
  description         = "A bot for ordering pizzas"
  locale              = "en-US"
  child_directed      = false
  voice_id            = "Joanna"
  process_behavior    = "BUILD"
  status              = "READY"

  clarification_prompt {
    max_attempts = 2
    messages     = [{
      content     = "Sorry, I didn't understand that. Can you please repeat?"
      content_type = "PlainText"
    }]
  }

  abort_statement {
    messages = [{
      content     = "I'm sorry, but I can't help you with that."
      content_type = "PlainText"
    }]
  }

  intents {
    name                = "OrderPizzaIntent"
    confirmation_prompt {
      max_attempts = 2
      messages     = [{
        content     = "Are you sure you want to order a pizza?"
        content_type = "PlainText"
      }]
    }

    conclusion_statement {
      messages = [{
        content     = "Thank you for your order! Your pizza will be delivered soon."
        content_type = "PlainText"
      }]
    }

    slots {
      name     = "PizzaType"
      slot_type = "PizzaType"
      value_elicitation_prompt {
        messages = [{
          content     = "What type of pizza would you like to order?"
          content_type = "PlainText"
        }]
        max_attempts = 2
      }
    }
    
    slots {
      name     = "Size"
      slot_type = "Size"
      value_elicitation_prompt {
        messages = [{
          content     = "What size pizza would you like?"
          content_type = "PlainText"
        }]
        max_attempts = 2
      }
    }
  }
}

resource "aws_lex_slot_type" "pizza_type_slot" {
  name        = "PizzaType"
  values      = ["Margherita", "Pepperoni", "Vegetarian", "BBQ Chicken"]
}

resource "aws_lex_slot_type" "size_slot" {
  name        = "Size"
  values      = ["Small", "Medium", "Large"]
}