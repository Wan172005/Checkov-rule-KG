provider "aws" {
  region = "us-west-2"
}

resource "aws_placement_group" "cluster_pg" {
  name     = "clustered-placement-group"
  strategy = "cluster"
}

resource "aws_instance" "clustered_instances" {
  count                     = 3
  ami                       = "ami-0c55b159cbfafe1f0" # Amazon Linux 2 AMI (replace with a valid AMI ID for your region)
  instance_type             = "t2.micro"
  placement_group           = aws_placement_group.cluster_pg.name
  key_name                  = "my-key-pair" # Replace with your key pair name
  vpc_security_group_ids    = ["sg-0123456789abcdef0"] # Replace with your security group ID
  subnet_id                 = "subnet-0123456789abcdef0" # Replace with your subnet ID

  tags = {
    Name = "ClusteredInstance-${count.index}"
  }
}