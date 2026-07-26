# trivy:ignore:AVD-AWS-0053 whether the balancer is internet-facing is the
# caller's decision, expressed through var.internal. A reusable module cannot
# make it, and forcing internal = true here would make the module unusable for
# the public case it exists to serve.
resource "aws_lb" "this" {
  name = var.name

  internal           = var.internal
  load_balancer_type = "application"
  subnets            = var.subnet_ids
  security_groups    = var.security_group_ids

  idle_timeout               = var.timeout.idle
  client_keep_alive          = var.timeout.keep_alive
  enable_http2               = var.enable_http2
  enable_deletion_protection = var.deletion_protection

  # AVD-AWS-0052: reject requests with malformed headers rather than passing
  # them to targets, where handling differs between implementations.
  drop_invalid_header_fields = true

  tags = merge(
    local.default_tags,
    {
      resource-type = "network-lb"
    },
    var.additional_tags
  )
}


resource "aws_lb_listener" "http" {
  count = var.listener_http.enable ? 1 : 0

  load_balancer_arn = aws_lb.this.arn
  port              = var.listener_http.port
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = var.listener_https.port
      protocol    = "HTTPS"
      status_code = var.listener_http.status_code
    }
  }

  tags = merge(
    local.default_tags,
    {
      resource-type     = "network-lb-listener"
      listener-protocol = "http"
    },
    var.additional_tags
  )

  depends_on = [aws_lb.this]
}


resource "aws_lb_listener" "https" {
  count = var.listener_https.enable ? 1 : 0

  load_balancer_arn = aws_lb.this.arn
  port              = var.listener_https.port
  protocol          = "HTTPS"
  ssl_policy        = var.listener_https.ssl_policy
  certificate_arn   = var.listener_https.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = var.listener_https.target_group_arn
  }

  tags = merge(
    local.default_tags,
    {
      resource-type     = "network-lb-listener"
      listener-protocol = "https"
    },
    var.additional_tags
  )

  depends_on = [aws_lb.this]
}
