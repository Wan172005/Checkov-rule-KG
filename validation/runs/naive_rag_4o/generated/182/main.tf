terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_sagemaker_human_task_ui" "example" {
  human_task_ui_name = "example-human-task-ui"

  ui_template {
    content = file("sagemaker-human-task-ui-template.html")
  }

  tags = {
    Environment = "Development"
    Project     = "SageMakerHumanTaskUI"
  }
}

# Create the HTML file for the Human Task UI template
resource "local_file" "human_task_ui_template" {
  filename = "sagemaker-human-task-ui-template.html"
  content  = <<EOT
<h1>TEST</h1>
EOT
}