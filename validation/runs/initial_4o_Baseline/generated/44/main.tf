provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lex_bot_role" {
  name = "lex-bot-role"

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

resource "aws_lex_bot" "pizza_order_bot" {
  name                = "PizzaOrderBot"
  description         = "A bot for ordering pizza"
  locale              = "en-US"
  child_directed      = false
  voice_id            = "Joanna"
  idle_statement_timeout = 300

  clarification_prompt {
    max_attempts = 2
    messages {
      content = "I'm sorry, I didn't understand that. Can you repeat?"
      content_type = "PlainText"
    }
  }

  abort_statement {
    messages {
      content = "I'm sorry, I cannot help you with that. Please try again later."
      content_type = "PlainText"
    }
  }

  intents {
    name = "OrderPizza"
    sample_utterances = [
      "I would like to order a pizza",
      "Can you help me order a pizza?"
    ]

    slots {
      name = "PizzaSize"
      slot_type = "PizzaSize"
      value_elicitation_prompt {
        messages {
          content = "What size of pizza would you like? (small, medium, large)"
          content_type = "PlainText"
        }
        max_attempts = 2
      }
    }

    slots {
      name = "PizzaToppings"
      slot_type = "PizzaToppings"
      value_elicitation_prompt {
        messages {
          content = "What toppings do you want on your pizza?"
          content_type = "PlainText"
        }
        max_attempts = 2
      }
    }

    fulfillment_activity {
      type = "ReturnIntent"
    }
  }

  slot_types {
    name = "PizzaSize"
    value_type = "PlainText"
    values {
      name = "small"
      synonym = []
    }
    values {
      name = "medium"
      synonym = []
    }
    values {
      name = "large"
      synonym = []
    }
  }

  slot_types {
    name = "PizzaToppings"
    value_type = "PlainText"
    values {
      name = "pepperoni"
      synonym = []
    }
    values {
      name = "mushrooms"
      synonym = []
    }
    values {
      name = "onions"
      synonym = []
    }
  }

  depends_on = [aws_iam_role.lex_bot_role]
}