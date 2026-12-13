# Resource: aws_dynamodb_global_table

Manages DynamoDB Global Tables V1 (version 2017.11.29). These are layered on top of existing DynamoDB Tables.

To instead manage DynamoDB Global Tables V2 (version 2019.11.21), use the aws_dynamodb_table resource replica configuration block.



Note: There are many restrictions before you can properly create DynamoDB Global Tables in multiple regions. See the AWS DynamoDB Global Table Requirements for more information.




## Example Usage

```hcl
provider "aws" {
  alias  = "us-east-1"
  region = "us-east-1"
}

provider "aws" {
  alias  = "us-west-2"
  region = "us-west-2"
}

resource "aws_dynamodb_table" "us-east-1" {
  provider = aws.us-east-1

  hash_key         = "myAttribute"
  name             = "myTable"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"
  read_capacity    = 1
  write_capacity   = 1

  attribute {
    name = "myAttribute"
    type = "S"
  }
}

resource "aws_dynamodb_table" "us-west-2" {
  provider = aws.us-west-2

  hash_key         = "myAttribute"
  name             = "myTable"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"
  read_capacity    = 1
  write_capacity   = 1

  attribute {
    name = "myAttribute"
    type = "S"
  }
}

resource "aws_dynamodb_global_table" "myTable" {
  depends_on = [
    aws_dynamodb_table.us-east-1,
    aws_dynamodb_table.us-west-2,
  ]
  provider = aws.us-east-1

  name = "myTable"

  replica {
    region_name = "us-east-1"
  }

  replica {
    region_name = "us-west-2"
  }
}
```


## Argument Reference

This resource supports the following arguments:

- `name` - (Required) The name of the global table. Must match underlying DynamoDB Table names in all regions.
- `replica` - (Required) Underlying DynamoDB Table. At least 1 replica must be defined. See below.


### Nested Fields


#### replica

- `region_name` - (Required) AWS region name of replica DynamoDB TableE.g., `us-east-1`


## Attribute Reference

This resource exports the following attributes in addition to the arguments above:

- `id` - The name of the DynamoDB Global Table
- `arn` - The ARN of the DynamoDB Global Table


## Import

In Terraform v1.5.0 and later, use an import block to import DynamoDB Global Tables using the global table name. For example:

```hcl
import {
  to = aws_dynamodb_global_table.MyTable
  id = "MyTable"
}
```

Using terraform import, import DynamoDB Global Tables using the global table name. For example:

```hcl
% terraform import aws_dynamodb_global_table.MyTable MyTable
```