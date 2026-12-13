# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Variables
variable "zone_id" {
  description = "The ID of the Route 53 hosted zone"
  type        = string
  default     = "Z3P5QSUBK4POTI" # Replace with your hosted zone ID
}

variable "record_name" {
  description = "The name of the DNS record"
  type        = string
  default     = "example.com" # Replace with your domain name
}

variable "ipv4_address" {
  description = "The IPv4 address to map the domain name to"
  type        = string
  default     = "192.0.2.1" # Replace with your desired IPv4 address
}

# Route 53 Record
resource "aws_route53_record" "a_record" {
  zone_id = var.zone_id
  name    = var.record_name
  type    = "A"
  ttl     = 300
  records = [var.ipv4_address]
}