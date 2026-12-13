# Resource: aws_lightsail_static_ip

Allocates a static IP address.

Lightsail is currently only supported in a limited number of AWS Regions, please see "Regions and Availability Zones in Amazon Lightsail" for more details




## Example Usage

```hcl
resource "aws_lightsail_static_ip" "test" {
  name = "example"
}
```


## Argument Reference

This resource supports the following arguments:

- `name` - (Required) The name for the allocated static IP


## Attribute Reference

This resource exports the following attributes in addition to the arguments above:

- `arn` - The ARN of the Lightsail static IP
- `ip_address` - The allocated static IP address
- `support_code` - The support code.