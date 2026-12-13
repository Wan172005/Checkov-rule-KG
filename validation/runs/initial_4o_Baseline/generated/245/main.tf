provider "aws" {
  region = "us-east-1"
}

resource "aws_neptune_parameter_group" "custom_parameter_group" {
  name        = "custom-neptune-parameter-group"
  family      = "neptune1"
  description = "Custom parameter group for Neptune"

  parameter {
    name  = "neptune_query_timeout"
    value = "120"
  }
}

resource "aws_neptune_cluster" "neptune_cluster" {
  cluster_identifier         = "example-neptune-cluster"
  engine                    = "neptune"
  engine_version            = "1.2.0.0"
  master_username           = "masteruser"
  master_password           = "MasterPass123!"
  db_parameter_group_name   = aws_neptune_parameter_group.custom_parameter_group.name

  skip_final_snapshot       = true
}

resource "aws_neptune_cluster_instance" "neptune_instance" {
  cluster_identifier = aws_neptune_cluster.neptune_cluster.id
  instance_class     = "db.r5.large"
  engine            = "neptune"
  parameter_group_name = aws_neptune_parameter_group.custom_parameter_group.name
}

resource "aws_security_group" "neptune_sg" {
  name        = "example-neptune-sg"
  description = "Allow connections to Neptune instance"
}

resource "aws_security_group_rule" "allow_subnet_access" {
  type        = "ingress"
  from_port   = 8182
  to_port     = 8182
  protocol    = "tcp"
  security_group_id = aws_security_group.neptune_sg.id
  cidr_blocks  = ["10.0.0.0/24"]
}

resource "aws_security_group_rule" "allow_neptune_from_sg" {
  type                   = "ingress"
  from_port              = 8182
  to_port                = 8182
  protocol               = "tcp"
  security_group_id     = aws_security_group.neptune_sg.id
  source_security_group_id = aws_security_group.neptune_sg.id
}

resource "aws_db_subnet_group" "neptune_subnet_group" {
  name       = "neptune-subnet-group"
  subnet_ids = ["subnet-0123456789abcdef0", "subnet-0abcdef1234567890"]

  tags = {
    Name = "Neptune subnet group"
  }
}

output "neptune_endpoint" {
  value = aws_neptune_cluster.neptune_cluster.endpoint
}