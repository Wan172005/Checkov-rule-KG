provider "aws" {
  region = "us-west-2"
}

resource "aws_rds_cluster" "mysql_cluster" {
  cluster_identifier      = "aurora-mysql-cluster"
  engine                  = "aurora-mysql"
  engine_version          = "5.7.mysql_aurora.2.03.2"
  availability_zones      = ["us-west-2a", "us-west-2b", "us-west-2c"]
  database_name           = "mydb"
  master_username         = "admin"
  master_password         = "securepassword123"
  backup_retention_period = 7
  preferred_backup_window = "07:00-09:00"
  allocated_storage       = 100
  storage_encrypted       = true
  deletion_protection     = true

  tags = {
    Name        = "aurora-mysql-cluster"
    Environment = "production"
  }
}

resource "aws_iam_role" "rds_monitoring_role" {
  name = "rds-monitoring-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "monitoring.rds.amazonaws.com"
        }
      }
    ]
  })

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
  count               = 3
  identifier          = "aurora-mysql-instance-${count.index + 1}"
  cluster_identifier  = aws_rds_cluster.mysql_cluster.cluster_identifier
  instance_class      = "db.r5.large"
  engine              = aws_rds_cluster.mysql_cluster.engine
  engine_version      = aws_rds_cluster.mysql_cluster.engine_version
  publicly_accessible = false

  tags = {
    Name        = "aurora-mysql-instance-${count.index + 1}"
    Environment = "production"
  }
}