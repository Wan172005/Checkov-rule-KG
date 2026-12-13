provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "lex_bot_role" {
  name               = "LexBotRole"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "lex.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy" "lex_bot_policy" {
  name   = "LexBotPolicy"
  role   = aws_iam_role.lex_bot_role.id
  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "lambda:InvokeFunction"
      ],
      "Resource": "*"
    }
  ]
}
EOF
}

resource "aws_lex_bot" "pizza_order_bot" {
  name        = "PizzaOrderBot"
  description = "A bot for ordering pizzas"
  role_arn    = aws_iam_role.lex_bot_role.arn
  locale      = "en-US"
  child_directed = false

  intent {
    intent_name = aws_lex_intent.select_pizza_size.name
    intent_version = aws_lex_intent.select_pizza_size.version
  }

  intent {
    intent_name = aws_lex_intent.select_pizza_quantity.name
    intent_version = aws_lex_intent.select_pizza_quantity.version
  }

  intent {
    intent_name = aws_lex_intent.select_pizza_type.name
    intent_version = aws_lex_intent.select_pizza_type.version
  }

  intent {
    intent_name = aws_lex_intent.select_delivery_time.name
    intent_version = aws_lex_intent.select_delivery_time.version
  }

  intent {
    intent_name = aws_lex_intent.confirm_order.name
    intent_version = aws_lex_intent.confirm_order.version
  }
}

resource "aws_lex_intent" "select_pizza_size" {
  name = "SelectPizzaSize"
  sample_utterances = [
    "I want a {PizzaSize} pizza",
    "Order a {PizzaSize} pizza"
  ]

  slot {
    name             = "PizzaSize"
    slot_constraint  = "Required"
    slot_type        = "AMAZON.Food"
    slot_type_version = "$LATEST"

    value_elicitation_prompt {
      max_attempts = 2
      message {
        content      = "What size of pizza would you like?"
        content_type = "PlainText"
      }
    }
  }

  fulfillment_activity {
    type = "ReturnIntent"
  }
}

resource "aws_lex_intent" "select_pizza_quantity" {
  name = "SelectPizzaQuantity"
  sample_utterances = [
    "I want {Quantity} pizzas",
    "Order {Quantity} pizzas"
  ]

  slot {
    name             = "Quantity"
    slot_constraint  = "Required"
    slot_type        = "AMAZON.Number"
    slot_type_version = "$LATEST"

    value_elicitation_prompt {
      max_attempts = 2
      message {
        content      = "How many pizzas would you like to order?"
        content_type = "PlainText"
      }
    }
  }

  fulfillment_activity {
    type = "ReturnIntent"
  }
}

resource "aws_lex_intent" "select_pizza_type" {
  name = "SelectPizzaType"
  sample_utterances = [
    "I want a {PizzaType} pizza",
    "Order a {PizzaType} pizza"
  ]

  slot {
    name             = "PizzaType"
    slot_constraint  = "Required"
    slot_type        = "AMAZON.Food"
    slot_type_version = "$LATEST"

    value_elicitation_prompt {
      max_attempts = 2
      message {
        content      = "What type of pizza would you like?"
        content_type = "PlainText"
      }
    }
  }

  fulfillment_activity {
    type = "ReturnIntent"
  }
}

resource "aws_lex_intent" "select_delivery_time" {
  name = "SelectDeliveryTime"
  sample_utterances = [
    "Deliver the pizza at {DeliveryTime}",
    "I want the pizza at {DeliveryTime}"
  ]

  slot {
    name             = "DeliveryTime"
    slot_constraint  = "Required"
    slot_type        = "AMAZON.TIME"
    slot_type_version = "$LATEST"

    value_elicitation_prompt {
      max_attempts = 2
      message {
        content      = "What time should we deliver the pizza?"
        content_type = "PlainText"
      }
    }
  }

  fulfillment_activity {
    type = "ReturnIntent"
  }
}

resource "aws_lex_intent" "confirm_order" {
  name = "ConfirmOrder"
  sample_utterances = [
    "Confirm my order",
    "Place the order"
  ]

  fulfillment_activity {
    type = "CodeHook"
    code_hook {
      message_version = "1.0"
      uri             = aws_lambda_function.order_fulfillment.arn
    }
  }
}

resource "aws_lambda_function" "order_fulfillment" {
  function_name = "OrderFulfillmentLambda"
  role          = aws_iam_role.lex_bot_role.arn
  runtime       = "nodejs14.x"
  handler       = "index.handler"
  source_code_hash = filebase64sha256("lambda_function.zip")

  filename = "lambda_function.zip"
}