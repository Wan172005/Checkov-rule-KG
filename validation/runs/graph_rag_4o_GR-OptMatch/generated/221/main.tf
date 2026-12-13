# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a DynamoDB table
resource "aws_dynamodb_table" "example" {
  name           = "example-dynamodb-table" # Unique name for the table
  billing_mode   = "PROVISIONED"            # Billing mode
  read_capacity  = 5                        # Read capacity units
  write_capacity = 5                        # Write capacity units
  hash_key       = "PrimaryKey"             # Hash key (partition key)

  # Define the attributes for the table
  attribute {
    name = "PrimaryKey"
    type = "S" # String type
  }

  # Add tags to the table
  tags = {
    Name        = "example-dynamodb-table"
    Environment = "development"
  }
}