# aws-application-load-balancer

Creates one Application Load Balancer with an optional HTTP listener that
redirects to HTTPS, and an optional HTTPS listener that forwards to a target
group. Target groups themselves are created elsewhere.

## Usage

```hcl
module "public_alb" {
  source = "git::https://gitlab.com/dalziel-engineering/automation/iac/modules/aws-application-load-balancer.git?ref=v0.1.0"

  name               = "platform-public"
  subnet_ids         = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  security_group_ids = [module.alb_sg.security_group_id]

  listener_https = {
    certificate_arn  = "arn:aws:acm:eu-west-2:111122223333:certificate/1234abcd-12ab-34cd-56ef-1234567890ab"
    target_group_arn = module.api_target_group.arn
  }

  additional_tags = {
    Environment = "production"
  }
}
```

Internal, with HTTP disabled and a longer idle timeout:

```hcl
module "internal_alb" {
  source = "git::https://gitlab.com/dalziel-engineering/automation/iac/modules/aws-application-load-balancer.git?ref=v0.1.0"

  name               = "platform-internal"
  subnet_ids         = ["subnet-0123456789abcdef2", "subnet-0123456789abcdef3"]
  security_group_ids = [module.internal_sg.security_group_id]

  internal            = true
  deletion_protection = false

  timeout = {
    idle = 300
  }

  listener_http = {
    enable = false
  }

  listener_https = {
    certificate_arn  = "arn:aws:acm:eu-west-2:111122223333:certificate/1234abcd-12ab-34cd-56ef-1234567890ab"
    target_group_arn = module.internal_target_group.arn
  }
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.10.0, < 2.0.0 |
| aws | ~> 6.0 |

## Providers

| Name | Version |
|------|---------|
| aws | ~> 6.0 |

## Modules

No modules.

## Resources

- [`aws_lb.this`](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb)
- [`aws_lb_listener.http`](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener)
- [`aws_lb_listener.https`](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener)

## Data Sources

This module reads no data sources.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| additional_tags | Map of additional tags to create on all resources | `map(string)` | `{}` | no |
| deletion_protection | Flag to control deletion protection on the ALB | `bool` | `true` | no |
| enable_http2 | Flag to control HTTP/2 on the ALB | `bool` | `true` | no |
| internal | Flag to set whether the ALB is internal (true) or Internet-facing (false) | `bool` | `false` | no |
| listener_http | HTTP listener configuration | <pre>object({<br/>    enable      = optional(bool, true)<br/>    port        = optional(number, 80)<br/>    redirect    = optional(bool, true)<br/>    status_code = optional(string, "HTTP_301")<br/>  })</pre> | `{}` | no |
| listener_https | HTTPS listener configuration | <pre>object({<br/>    enable           = optional(bool, true)<br/>    port             = optional(number, 443)<br/>    ssl_policy       = optional(string, "ELBSecurityPolicy-TLS13-1-2-2021-06")<br/>    certificate_arn  = optional(string)<br/>    target_group_arn = optional(string)<br/>  })</pre> | `{}` | no |
| name | Name of the load balancer | `string` | n/a | yes |
| security_group_ids | List of security group IDs to associate with the ALB | `list(string)` | n/a | yes |
| subnet_ids | List of subnet IDs to create load balancer nodes in | `list(string)` | n/a | yes |
| timeout | Maximum allowed time before closing a connection | <pre>object({<br/>    idle       = optional(number, 60)<br/>    keep_alive = optional(number, 3600)<br/>  })</pre> | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| arn | ARN of the ALB |
| dns_name | DNS name of the ALB |
| id | ID of the ALB |
| listener_http_arn | ARN of the HTTP listener |
| listener_https_arn | ARN of the HTTPS listener |
| zone_id | Route 53 hosted zone ID of the ALB (used for DNS alias records) |
<!-- END_TF_DOCS -->

## Input Detail

### `timeout`

| Attribute    | Description                                                          | Default |
|--------------|----------------------------------------------------------------------|---------|
| `idle`       | Seconds an idle connection is held open, 1 to 4000                    | `60`    |
| `keep_alive` | Seconds a client keep-alive connection is held, 60 to 604800          | `3600`  |

### `listener_http`

| Attribute     | Description                                                   | Default      |
|---------------|---------------------------------------------------------------|--------------|
| `enable`      | Creates the HTTP listener                                      | `true`       |
| `port`        | Port the HTTP listener binds                                   | `80`         |
| `redirect`    | Declared but never read. See Limitations                       | `true`       |
| `status_code` | Redirect status, `HTTP_301` or `HTTP_302`                      | `"HTTP_301"` |

### `listener_https`

| Attribute          | Description                                            | Default                                 |
|--------------------|--------------------------------------------------------|-----------------------------------------|
| `enable`           | Creates the HTTPS listener                              | `true`                                  |
| `port`             | Port the HTTPS listener binds                           | `443`                                   |
| `ssl_policy`       | Negotiation policy                                      | `"ELBSecurityPolicy-TLS13-1-2-2021-06"` |
| `certificate_arn`  | ACM certificate. Required when `enable` is true         | `null`                                  |
| `target_group_arn` | Forward target. Required when `enable` is true          | `null`                                  |

## Behaviour

- The HTTP listener's only action is a redirect to HTTPS on
  `listener_https.port`. It reads that port whether or not the HTTPS listener
  is enabled.
- `drop_invalid_header_fields` is always on, so requests with malformed headers
  are rejected at the load balancer rather than passed to targets.
- `deletion_protection` defaults to true. A `destroy` fails until the value is
  set to false and applied first.
- Tags are `managed-by = "terraform"`, then a `resource-type` tag, then
  `additional_tags`. Listeners additionally carry `listener-protocol`, `http`
  or `https`. A caller can override any of them by setting the same key.
- `listener_http_arn` and `listener_https_arn` are null when the corresponding
  listener is disabled, rather than the plan failing on an empty list.
- `name` forces replacement, and replacement means a new DNS name. Anything
  pointing at `dns_name` or `zone_id` needs updating with it.

## Limitations

- `listener_http.redirect` is declared and never read. The HTTP listener always
  redirects, so setting it to false changes nothing. Disable the listener with
  `listener_http.enable = false` instead.
- Enabling HTTP while disabling HTTPS produces a listener redirecting to a port
  with nothing bound to it. The two are not validated against each other.
- One HTTPS listener forwarding to one target group. Host and path routing
  rules, several certificates, and SNI need `aws_lb_listener_rule` and
  `aws_lb_listener_certificate` resources outside this module.
- The ALB is tagged `resource-type = "network-lb"` even though it is an
  application load balancer. The value is left as it is because changing it
  would rewrite tags on live load balancers.
- `name` is validated only for length, 2 to 32 characters. AWS additionally
  requires letters, digits, and hyphens only, and no leading or trailing
  hyphen.
- Access logs, connection logs, WAF association, and cross-zone settings are
  out of scope.
- `subnet_ids` is passed straight through and is not checked for the two
  availability zones an ALB requires.

## Examples

This module ships no `example/` directory. See [Usage](#usage) above.
