provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "rds_cluster_role" {
  name               = "rds-cluster-role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "rds.amazonaws.com"
      }
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "rds_cluster_policy" {
  role       = aws_iam_role.rds_cluster_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSFullAccess"
}

resource "aws_rds_cluster" "aurora_postgresql" {
  cluster_identifier      = "aurora-postgresql-cluster"
  engine                  = "aurora-postgresql"
  engine_version          = "13.4" # Specify a valid Aurora PostgreSQL engine version
  availability_zones      = ["us-west-2a", "us-west-2b", "us-west-2c"]
  database_name           = "mydb"
  master_username         = "admin"
  master_password         = "securepassword123" # Ensure this meets AWS password requirements
  backup_retention_period = 7
  preferred_backup_window = "08:00-10:00"
  iam_roles               = [aws_iam_role.rds_cluster_role.arn]
  storage_encrypted       = true
  deletion_protection     = true
  skip_final_snapshot     = false
}

resource "aws_rds_cluster_instance" "aurora_postgresql_instance" {
  count               = 2
  identifier          = "aurora-postgresql-instance-${count.index + 1}"
  cluster_identifier  = aws_rds_cluster.aurora_postgresql.id
  instance_class      = "db.r6g.large" # Specify a valid instance class
  engine              = aws_rds_cluster.aurora_postgresql.engine
  engine_version      = aws_rds_cluster.aurora_postgresql.engine_version
  publicly_accessible = false
}

output "rds_cluster_endpoint" {
  value = aws_rds_cluster.aurora_postgresql.endpoint
}

output "rds_cluster_reader_endpoint" {
  value = aws_rds_cluster.aurora_postgresql.reader_endpoint
}