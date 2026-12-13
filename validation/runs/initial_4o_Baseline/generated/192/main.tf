provider "aws" {
  region = "us-east-1"
}

resource "aws_placement_group" "example" {
  name     = "example-placement-group"
  strategy = "cluster"
}

resource "aws_instance" "example" {
  count             = 3
  ami               = "ami-0c55b159cbfafe01e" # Replace with a valid AMI ID for your region
  instance_type    = "t2.micro"
  placement_group   = aws_placement_group.example.name

  tags = {
    Name = "ExampleInstance-${count.index + 1}"
  }
}