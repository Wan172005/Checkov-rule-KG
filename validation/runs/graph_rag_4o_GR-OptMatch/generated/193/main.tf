provider "aws" {
  region = "us-east-1"
}

# IAM Role for Kendra Index
resource "aws_iam_role" "kendra_role" {
  name = "kendra-index-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "kendra.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "kendra_policy" {
  name        = "kendra-policy"
  description = "Policy for Kendra to access CloudWatch logs and metrics"
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "cloudwatch:PutMetricData"
        ],
        Effect   = "Allow",
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "kendra_policy_attachment" {
  role       = aws_iam_role.kendra_role.name
  policy_arn = aws_iam_policy.kendra_policy.arn
}

# Amazon Kendra Index
resource "aws_kendra_index" "example" {
  name     = "example-kendra-index"
  role_arn = aws_iam_role.kendra_role.arn

  description = "Kendra index for document search"
  edition     = "DEVELOPER_EDITION"

  capacity_units {
    query_capacity_units   = 2
    storage_capacity_units = 5
  }

  document_metadata_configuration_updates {
    name = "document_title"
    type = "STRING_VALUE"
    search {
      displayable = true
      searchable  = true
      sortable    = true
    }
    relevance {
      importance = 2
    }
  }
}

# Amazon RDS Instance
resource "aws_db_instance" "optimized_db" {
  allocated_storage             = 20
  db_name                       = "optimizeddb"
  engine                        = "mysql"
  engine_version                = "8.0"
  instance_class                = "db.t3.micro"
  username                      = "admin"
  password                      = "securepassword123"
  parameter_group_name          = "default.mysql8.0"
  skip_final_snapshot           = true
  monitoring_interval           = 60
  performance_insights_enabled  = true
  performance_insights_retention_period = 7
  publicly_accessible           = false
  tags = {
    Environment = "Production"
  }
}