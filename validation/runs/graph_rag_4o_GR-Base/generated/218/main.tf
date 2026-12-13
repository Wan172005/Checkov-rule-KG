provider "aws" {
  region = "us-east-1"
}

resource "aws_rds_cluster" "mysql_cluster" {
  cluster_identifier      = "aurora-mysql-cluster"
  engine                  = "aurora-mysql"
  engine_version          = "5.7.mysql_aurora.2.03.2"
  availability_zones      = ["us-east-1a", "us-east-1b", "us-east-1c"]
  database_name           = "mydb"
  master_username         = "admin"
  master_password         = "securepassword123"
  backup_retention_period = 7
  preferred_backup_window = "03:00-05:00"
  allocated_storage       = 100
  storage_encrypted       = true
  deletion_protection     = true

  tags = {
    Name        = "aurora-mysql-cluster"
    Environment = "production"
  }
}

resource "aws_security_group" "rds_security_group" {
  name        = "rds-security-group"
  description = "Security group for RDS cluster"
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
    Name        = "rds-security-group"
    Environment = "production"
  }
}

resource "aws_iam_role" "rds_monitoring_role" {
  name               = "rds-monitoring-role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "monitoring.rds.amazonaws.com"
      }
    }
  ]
}
EOF

  tags = {
    Name        = "rds-monitoring-role"
    Environment = "production"
  }
}

resource "aws_iam_role_policy_attachment" "rds_monitoring_policy" {
  role       = aws_iam_role.rds_monitoring_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

resource "aws_rds_cluster_instance" "mysql_instance" {
  count               = 2
  identifier          = "aurora-mysql-instance-${count.index}"
  cluster_identifier  = aws_rds_cluster.mysql_cluster.cluster_identifier
  instance_class      = "db.r5.large"
  engine              = aws_rds_cluster.mysql_cluster.engine
  publicly_accessible = false
  monitoring_role_arn = aws_iam_role.rds_monitoring_role.arn

  tags = {
    Name        = "aurora-mysql-instance-${count.index}"
    Environment = "production"
  }
}