provider "aws" {
  region = "us-west-2"
}

resource "aws_security_group" "aurora_sg" {
  name        = "aurora-cluster-sg"
  description = "Security group for Aurora MySQL cluster"

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Allow access from anywhere (adjust as needed for security)
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "aurora-cluster-sg"
  }
}

resource "aws_rds_cluster" "aurora_cluster" {
  cluster_identifier      = "aurora-cluster-demo"
  engine                  = "aurora-mysql"
  engine_version          = "5.7.mysql_aurora.2.10.2" # Example version, adjust as needed
  database_name           = "mydb"
  master_username         = "admin"
  master_password         = "securepassword123" # Replace with a secure password
  backup_retention_period = 7
  preferred_backup_window = "07:00-09:00"
  storage_encrypted       = true
  vpc_security_group_ids  = [aws_security_group.aurora_sg.id]

  availability_zones = ["us-west-2a", "us-west-2b", "us-west-2c"]

  tags = {
    Name = "aurora-cluster-demo"
  }
}