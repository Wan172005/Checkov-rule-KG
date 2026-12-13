# Resource: aws_iam_group

Provides an IAM group.

Using aws_iam_group_membership or aws_iam_user_group_membership resources in addition to manually managing user/group membership using the console may lead to configuration drift or conflicts. For this reason, it's recommended to either manage membership entirely with Terraform or entirely within the AWS console.




## Example Usage

```hcl
resource "aws_iam_group" "developers" {
  name = "developers"
  path = "/users/"
}
```


## Argument Reference

This resource supports the following arguments:

- `name` - (Required) The group's name. The name must consist of upper and lowercase alphanumeric characters with no spaces. You can also include any of the following characters: `=,.@-_.`. Group names are not distinguished by case. For example, you cannot create groups named both "ADMINS" and "admins".
- `path` - (Optional, default "/") Path in which to create the group.


## Attribute Reference

This resource exports the following attributes in addition to the arguments above:

- `id` - The group's name.
- `arn` - The ARN assigned by AWS for this group.
- `name` - The group's name.
- `path` - The path of the group in IAM.
- `unique_id` - The unique ID assigned by AWS.


## Import

In Terraform v1.5.0 and later, use an import block to import IAM Groups using the name. For example:

```hcl
import {
  to = aws_iam_group.developers
  id = "developers"
}
```

Using terraform import, import IAM Groups using the name. For example:

```hcl
% terraform import aws_iam_group.developers developers
```