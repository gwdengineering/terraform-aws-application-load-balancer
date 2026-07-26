output "id" {
  description = "ID of the ALB"
  value       = aws_lb.this.id
}

output "zone_id" {
  description = "Route 53 hosted zone ID of the ALB (used for DNS alias records)"
  value       = aws_lb.this.zone_id
}

output "dns_name" {
  description = "DNS name of the ALB"
  value       = aws_lb.this.dns_name
}

output "arn" {
  description = "ARN of the ALB"
  value       = aws_lb.this.arn
}

output "listener_http_arn" {
  description = "ARN of the HTTP listener"
  value       = length(aws_lb_listener.http) > 0 ? aws_lb_listener.http[0].arn : null
}

output "listener_https_arn" {
  description = "ARN of the HTTPS listener"
  value       = length(aws_lb_listener.https) > 0 ? aws_lb_listener.https[0].arn : null
}
