# Provider Configuration
provider "aws" {
  region = "us-west-2" # Specify the AWS region
}

# Create an EC2 Placement Group with clustering strategy
resource "aws_placement_group" "cluster_pg" {
  name     = "cluster-placement-group"
  strategy = "cluster"
}

# Create 3 EC2 Instances within the Placement Group
resource "aws_instance" "clustered_instances" {
  count                     = 3
  ami                       = "ami-0c55b159cbfafe1f0" # Replace with a valid AMI ID for your region
  instance_type             = "t2.micro" # Instance type
  placement_group           = aws_placement_group.cluster_pg.name
  key_name                  = "my-key-pair" # Replace with your key pair name
  vpc_security_group_ids    = ["sg-12345678"] # Replace with a valid security group ID
  subnet_id                 = "subnet-12345678" # Replace with a valid subnet ID

  tags = {
    Name = "Clustered-Instance-${count.index + 1}"
  }
}

# Output the instance IDs
output "instance_ids" {
  value = aws_instance.clustered_instances[*].id
}

# Output the placement group name
output "placement_group_name" {
  value = aws_placement_group.cluster_pg.name
}