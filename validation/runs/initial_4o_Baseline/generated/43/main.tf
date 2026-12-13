provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "lex_bot_role" {
  name               = "lex_bot_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Principal = {
        Service = "lex.amazonaws.com"
      }
      Effect    = "Allow"
      Sid       = "
    }]
  })
}

resource "aws_iam_role_policy" "lex_bot_policy" {
  name   = "lex_bot_policy"
  role   = aws_iam_role.lex_bot_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
      {
        Action   = "polly:SynthesizeSpeech"
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_lex_bot" "my_bot" {
  name                = "MyLexBot"
  description         = "A bot that can take multiple slot values."
  locale              = "en-US"
  child_directed      = false
  voice_id            = "Joanna"
  process_behavior    = "SAVE"
  
  intent {
    name = "OrderPizza"

    slot {
      name        = "Topping"
      slot_type   = "ToppingType"
      prompt      = "What topping would you like?"
      required    = true
    }
    
    slot {
      name        = "Size"
      slot_type   = "SizeType"
      prompt      = "What size do you want?"
      required    = true
    }
    
    slot {
      name        = "Crust"
      slot_type   = "CrustType"
      prompt      = "What type of crust do you prefer?"
      required    = false
    }
  }
  
  slot_type {
    name = "ToppingType"

    value {
      name  = "Pepperoni"
      synonyms = ["Pepperoni"]
    }
    value {
      name  = "Mushrooms"
      synonyms = ["Mushrooms", "Mushroom"]
    }
    value {
      name  = "Onions"
      synonyms = ["Onions", "Onion"]
    }
  }
  
  slot_type {
    name = "SizeType"

    value {
      name  = "Small"
      synonyms = ["Small"]
    }
    value {
      name  = "Medium"
      synonyms = ["Medium"]
    }
    value {
      name  = "Large"
      synonyms = ["Large"]
    }
  }
  
  slot_type {
    name = "CrustType"

    value {
      name  = "Thin"
      synonyms = ["Thin"]
    }
    value {
      name  = "Thick"
      synonyms = ["Thick"]
    }
  }
}