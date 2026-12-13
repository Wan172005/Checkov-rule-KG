terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "wordpress" {
  name              = "wordpress-instance"
  availability_zone = "us-east-1a"
  blueprint_id      = "wordpress"
  bundle_id         = "small_1_0"
  key_pair_name     = "wordpress-keypair"

  tags = {
    Environment = "Production"
  }
}