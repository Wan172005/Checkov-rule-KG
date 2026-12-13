# Resource: aws_cloudfront_origin_access_control

Manages an AWS CloudFront Origin Access Control, which is used by CloudFront Distributions with an Amazon S3 bucket as the origin.

Read more about Origin Access Control in the CloudFront Developer Guide.


## Example Usage


### Basic Usage

```hcl
resource "aws_cloudfront_origin_access_control" "example" {
  name                              = "example"
  description                       = "Example Policy"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}
```


## Argument Reference

The following arguments are required:

- `name` - (Required) A name that identifies the Origin Access Control.
- `description` - (Optional) The description of the Origin Access Control. Defaults to "Managed by Terraform" if omitted.
- `origin_access_control_origin_type` - (Required) The type of origin that this Origin Access Control is for. Valid values are `lambda`, `mediapackagev2`, `mediastore`, and `s3`.
- `signing_behavior` - (Required) Specifies which requests CloudFront signs. Specify `always` for the most common use case. Allowed values: `always`, `never`, and `no-override`.
- `signing_protocol` - (Required) Determines how CloudFront signs (authenticates) requests. The only valid value is `sigv4`.


## Attribute Reference

This resource exports the following attributes in addition to the arguments above:

- `arn` - The Origin Access Control ARN.
- `id` - The unique identifier of this Origin Access Control.
- `etag` - The current version of this Origin Access Control.


## Import

In Terraform v1.5.0 and later, use an import block to import CloudFront Origin Access Control using the id. For example:

```hcl
import {
  to = aws_cloudfront_origin_access_control.example
  id = "E327GJI25M56DG"
}
```

Using terraform import, import CloudFront Origin Access Control using the id. For example:

```hcl
% terraform import aws_cloudfront_origin_access_control.example E327GJI25M56DG
```