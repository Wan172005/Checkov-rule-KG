# Resource: aws_lightsail_static_ip_attachment

Provides a static IP address attachment - relationship between a Lightsail static IP & Lightsail instance.

Lightsail is currently only supported in a limited number of AWS Regions, please see "Regions and Availability Zones in Amazon Lightsail" for more details




## Example Usage

```hcl
resource "aws_lightsail_static_ip_attachment" "test" {
  static_ip_name = aws_lightsail_static_ip.test.id
  instance_name  = aws_lightsail_instance.test.id
}

resource "aws_lightsail_static_ip" "test" {
  name = "example"
}

resource "aws_lightsail_instance" "test" {
  name              = "example"
  availability_zone = "us-east-1b"
  blueprint_id      = "string"
  bundle_id         = "string"
  key_pair_name     = "some_key_name"
}
```


## Argument Reference

This resource supports the following arguments:

- `static_ip_name` - (Required) The name of the allocated static IP
- `instance_name` - (Required) The name of the Lightsail instance to attach the IP to


## Attribute Reference

This resource exports the following attributes in addition to the arguments above:

- `ip_address` - The allocated static IP address