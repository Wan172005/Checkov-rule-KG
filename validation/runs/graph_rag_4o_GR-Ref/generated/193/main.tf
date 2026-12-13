provider "aws" {
  region = "us-east-1"
}

# IAM Role for Kendra Index
data "aws_iam_policy_document" "kendra_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["kendra.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "kendra_role" {
  name               = "kendra_index_role"
  assume_role_policy = data.aws_iam_policy_document.kendra_assume_role_policy.json

  tags = {
    Name = "KendraIndexRole"
  }
}

# Amazon Kendra Index
resource "aws_kendra_index" "example" {
  name     = "example-index"
  role_arn = aws_iam_role.kendra_role.arn

  tags = {
    Environment = "Production"
    Project     = "DatabaseOptimization"
  }

  # Optional: Metadata configuration for optimizing search queries
  document_metadata_configuration_updates {
    name = "category"
    type = "STRING_VALUE"
    search {
      displayable = true
      facetable   = true
      searchable  = true
      sortable    = true
    }
    relevance {
      importance = 1
    }
  }

  document_metadata_configuration_updates {
    name = "created_at"
    type = "DATE_VALUE"
    search {
      displayable = false
      facetable   = true
      searchable  = false
      sortable    = true
    }
    relevance {
      freshness  = true
      importance = 2
    }
  }
}