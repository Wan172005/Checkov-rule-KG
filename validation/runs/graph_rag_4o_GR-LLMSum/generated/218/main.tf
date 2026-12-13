provider "aws" {
  region = "us-east-1"
}

resource "aws_rds_cluster" "mysql_cluster" {
  cluster_identifier        = "mysql-cluster-example"
  availability_zones        = ["us-east-1a", "us-east-1b", "us-east-1c"]
  engine                    = "mysql"
  db_cluster_instance_class = "db.m6g.xlarge"
  storage_type              = "io1"
  allocated_storage         = 100
  iops                      = 1000
  master_username           = "admin"
  master_password           = "securepassword123"
  backup_retention_period   = 7
  preferred_backup_window   = "07:00-09:00"
  preferred_maintenance_window = "sun:10:00-sun:12:00"
  deletion_protection       = true
  tags = {
    Name        = "MySQLCluster"
    Environment = "Production"
  }
}

resource "aws_security_group" "rds_security_group" {
  name        = "rds-security-group"
  description = "Allow MySQL traffic"
  vpc_id      = "vpc-12345678" # Replace with your VPC ID

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Replace with specific CIDR blocks for better security
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "RDS Security Group"
    Environment = "Production"
  }
}

resource "aws_rds_cluster_instance" "mysql_instance" {
  count                     = 3
  identifier                = "mysql-instance-${count.index}"
  cluster_identifier        = aws_rds_cluster.mysql_cluster.id
  instance_class            = "db.m6g.xlarge"
  engine                    = aws_rds_cluster.mysql_cluster.engine
  publicly_accessible       = false
  db_subnet_group_name      = "default" # Replace with your DB subnet group name
  tags = {
    Name        = "MySQLInstance-${count.index}"
    Environment = "Production"
  }
}