provider "aws" {
  region = "us-west-2"
}

resource "aws_kendra_data_source" "example" {
  name             = "example-data-source"
  index_id        = aws_kendra_index.example.id
  type             = "S3"
  schedule         = "AT_RATE(1 DAY)"

  configuration {
    s3_configuration {
      bucket_arn = aws_s3_bucket.example.arn
      inclusion_prefixes = ["include-prefix/"]
      exclusion_patterns = ["exclude-pattern/*"]

      document_metadata_configuration {
        name = "documentAttributes"
        type = "S3ObjectMetadata"
      }
    }
  }

  role_arn = aws_iam_role.kendra_role.arn
}

resource "aws_iam_role" "kendra_role" {
  name               = "kendra-data-source-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "kendra.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_kendra_index" "example" {
  name               = "example-kendra-index"
  role_arn          = aws_iam_role.kendra_role.arn
  description       = "An example Kendra index"
  edition           = "DEV"

  document_metadata_configurations {
    name = "example-metadata-configuration"
    type = "STRING"
  }
}

resource "aws_s3_bucket" "example" {
  bucket = "example-kendra-data-bucket"
  acl    = "private"
}