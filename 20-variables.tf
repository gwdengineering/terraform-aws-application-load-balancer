variable "name" {
  description = "Name of the load balancer"
  type        = string

  nullable = false

  validation {
    condition     = length(var.name) >= 2 && length(var.name) <= 32
    error_message = "name must be between 2 and 32 characters."
  }
}

variable "subnet_ids" {
  description = "List of subnet IDs to create load balancer nodes in"
  type        = list(string)
  nullable    = false
}

variable "security_group_ids" {
  description = "List of security group IDs to associate with the ALB"
  type        = list(string)
  nullable    = false
}

variable "internal" {
  description = "Flag to set whether the ALB is internal (true) or Internet-facing (false)"
  type        = bool
  default     = false
  nullable    = false
}

variable "enable_http2" {
  description = "Flag to control HTTP/2 on the ALB"
  type        = bool
  default     = true
  nullable    = false
}

variable "deletion_protection" {
  description = "Flag to control deletion protection on the ALB"
  type        = bool
  default     = true
  nullable    = false
}

variable "timeout" {
  description = "Maximum allowed time before closing a connection"

  type = object({
    idle       = optional(number, 60)
    keep_alive = optional(number, 3600)
  })

  default = {}

  nullable = false

  validation {
    condition     = var.timeout.idle >= 1 && var.timeout.idle <= 4000
    error_message = "timeout.idle must be between 1 and 4000 seconds."
  }

  validation {
    condition     = var.timeout.keep_alive >= 60 && var.timeout.keep_alive <= 604800
    error_message = "timeout.keep_alive must be between 60 and 604800 seconds."
  }
}

variable "listener_http" {
  description = "HTTP listener configuration"

  type = object({
    enable      = optional(bool, true)
    port        = optional(number, 80)
    redirect    = optional(bool, true)
    status_code = optional(string, "HTTP_301")
  })

  default  = {}
  nullable = false
}


variable "listener_https" {
  description = "HTTPS listener configuration"

  type = object({
    enable           = optional(bool, true)
    port             = optional(number, 443)
    ssl_policy       = optional(string, "ELBSecurityPolicy-TLS13-1-2-2021-06")
    certificate_arn  = optional(string)
    target_group_arn = optional(string)
  })

  default  = {}
  nullable = false

  validation {
    condition     = var.listener_https.enable == false || (var.listener_https.enable && var.listener_https.certificate_arn != null && length(var.listener_https.certificate_arn) > 0)
    error_message = "listener_https.certificate_arn must be set when listener_https is enabled."
  }

  validation {
    condition     = var.listener_https.enable == false || (var.listener_https.enable && var.listener_https.target_group_arn != null && length(var.listener_https.target_group_arn) > 0)
    error_message = "listener_https.target_group_arn must be set when listener_https is enabled."
  }
}


variable "additional_tags" {
  description = "Map of additional tags to create on all resources"
  type        = map(string)
  default     = {}
  nullable    = false
}
