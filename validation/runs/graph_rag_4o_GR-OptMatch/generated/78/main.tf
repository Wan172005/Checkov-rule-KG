# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a Route 53 hosted zone
resource "aws_route53_zone" "example53" {
  name         = "example53.com" # Name of the hosted zone
  comment      = "Managed by Terraform" # Optional comment
  force_destroy = false # Prevent automatic deletion of records when the zone is destroyed

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}