# aws-application-load-balancer

Creates an Application Load Balancer with its listeners.

## Usage

```hcl
module "application_load_balancer" {
  source = "git::https://gitlab.com/dalziel-engineering/automation/iac/modules/aws-application-load-balancer.git?ref=v0.1.0"

  name = # required
  subnet_ids = # required
  security_group_ids = # required
}
```

## Requirements

| Name | Version |
|---|---|
| OpenTofu / Terraform | >= 1.10.0, < 2.0.0 |
| AWS provider | ~> 6.0 |

## Resources

- `aws_lb.this`
- `aws_lb_listener.http`
- `aws_lb_listener.https`

## Inputs

| Name | Description | Type | Required |
|---|---|---|---|
| `name` | Name of the load balancer | `string` | yes |
| `subnet_ids` | List of subnet IDs to create load balancer nodes in | `list(string)` | yes |
| `security_group_ids` | List of security group IDs to associate with the ALB | `list(string)` | yes |
| `internal` | Flag to set whether the ALB is internal (true) or Internet-facing (false) | `bool` | no |
| `enable_http2` | Flag to control HTTP/2 on the ALB | `bool` | no |
| `deletion_protection` | Flag to control deletion protection on the ALB | `bool` | no |
| `timeout` | Maximum allowed time before closing a connection | `object({` | no |
| `listener_http` | HTTP listener configuration | `object({` | no |
| `listener_https` | HTTPS listener configuration | `object({` | no |
| `additional_tags` | Map of additional tags to create on all resources | `map(string)` | no |

## Outputs

| Name | Description |
|---|---|
| `id` | ID of the ALB |
| `zone_id` | Route 53 hosted zone ID of the ALB (used for DNS alias records) |
| `dns_name` | DNS name of the ALB |
| `arn` | ARN of the ALB |
| `listener_http_arn` | ARN of the HTTP listener |
| `listener_https_arn` | ARN of the HTTPS listener |

## Limitations

Provider configuration is supplied by the caller; this module declares its requirements
but configures no provider of its own.
