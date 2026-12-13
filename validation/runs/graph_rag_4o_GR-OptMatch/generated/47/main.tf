provider "aws" {
  region = "us-east-1"
}

# Intent 1: OrderPizza
resource "aws_lex_intent" "order_pizza" {
  name        = "OrderPizza"
  description = "Intent to order a pizza"

  sample_utterances = [
    "I want to order a pizza",
    "Order a {PizzaSize} pizza",
    "I need {Quantity} pizzas",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  slot {
    name              = "PizzaSize"
    description       = "The size of the pizza"
    slot_constraint   = "Required"
    slot_type         = "AMAZON.Food"
    slot_type_version = "$$LATEST"
    priority          = 1

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What size pizza would you like? (Small, Medium, Large)"
        content_type = "PlainText"
      }
    }
  }

  slot {
    name              = "Quantity"
    description       = "The number of pizzas to order"
    slot_constraint   = "Required"
    slot_type         = "AMAZON.NUMBER"
    slot_type_version = "$$LATEST"
    priority          = 2

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "How many pizzas would you like to order?"
        content_type = "PlainText"
      }
    }
  }
}

# Intent 2: CancelOrder
resource "aws_lex_intent" "cancel_order" {
  name        = "CancelOrder"
  description = "Intent to cancel a pizza order"

  sample_utterances = [
    "Cancel my order",
    "I want to cancel my pizza order",
    "Stop my order",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }
}

# Intent 3: TrackOrder
resource "aws_lex_intent" "track_order" {
  name        = "TrackOrder"
  description = "Intent to track a pizza order"

  sample_utterances = [
    "Where is my pizza?",
    "Track my order",
    "I want to know the status of my order",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }
}

# Intent 4: ModifyOrder
resource "aws_lex_intent" "modify_order" {
  name        = "ModifyOrder"
  description = "Intent to modify an existing pizza order"

  sample_utterances = [
    "I want to change my order",
    "Modify my pizza order",
    "Can I update my order?",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  slot {
    name              = "NewPizzaSize"
    description       = "The new size of the pizza"
    slot_constraint   = "Optional"
    slot_type         = "AMAZON.Food"
    slot_type_version = "$$LATEST"
    priority          = 1

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What size would you like to change your pizza to? (Small, Medium, Large)"
        content_type = "PlainText"
      }
    }
  }
}

# Intent 5: AddToppings
resource "aws_lex_intent" "add_toppings" {
  name        = "AddToppings"
  description = "Intent to add toppings to a pizza order"

  sample_utterances = [
    "Add toppings to my pizza",
    "I want extra toppings",
    "Can I add {Topping} to my pizza?",
  ]

  fulfillment_activity {
    type = "ReturnIntent"
  }

  slot {
    name              = "Topping"
    description       = "The topping to add to the pizza"
    slot_constraint   = "Required"
    slot_type         = "AMAZON.Food"
    slot_type_version = "$$LATEST"
    priority          = 1

    value_elicitation_prompt {
      max_attempts = 2

      message {
        content      = "What topping would you like to add?"
        content_type = "PlainText"
      }
    }
  }
}

# Lex Bot
resource "aws_lex_bot" "pizza_order_bot" {
  name        = "PizzaOrderBot"
  description = "A bot to handle pizza orders"

  intents {
    intent_name    = aws_lex_intent.order_pizza.name
    intent_version = "$$LATEST"
  }

  intents {
    intent_name    = aws_lex_intent.cancel_order.name
    intent_version = "$$LATEST"
  }

  intents {
    intent_name    = aws_lex_intent.track_order.name
    intent_version = "$$LATEST"
  }

  intents {
    intent_name    = aws_lex_intent.modify_order.name
    intent_version = "$$LATEST"
  }

  intents {
    intent_name    = aws_lex_intent.add_toppings.name
    intent_version = "$$LATEST"
  }

  child_directed = false
  locale         = "en-US"
  voice_id       = "Joanna"
}