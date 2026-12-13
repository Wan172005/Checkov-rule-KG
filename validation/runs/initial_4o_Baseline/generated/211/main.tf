provider "aws" {
  region = "us-east-2"
}

resource "aws_msk_cluster" "serverless_msk" {
  cluster_name = "serverless-cluster"
  kafka_version = "2.8.1"

  # Configuration for the serverless cluster
  serverless {
    capacity {
      min_capacity = "0.5"
      max_capacity = "4.0"
    }

    networking {
      client_authentication {
        tls {
          enabled       = true
          certificate_authority_arn = "arn:aws:acm:us-east-2:123456789012:certificate/sample-cert"
        }
      }
    }
  }

  tags = {
    Environment = "Production"
  }
}

resource "aws_iam_role" "msk_role" {
  name = "msk_serverless_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "kafka.amazonaws.com"
        }
        Effect = "Allow"
        Sid = "
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "msk_policy" {
  role       = aws_iam_role.msk_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSMSKFullAccess"
}