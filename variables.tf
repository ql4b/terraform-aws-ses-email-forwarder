variable "domain_name" {
  type        = string
  description = "Domain used for inbound email receiving"
}

variable "recipients" {
  type        = list(string)
  description = "Email addresses handled by the SES receipt rule"
}

variable "forward_to" {
  type        = list(string)
  description = "Destination email addresses where messages are forwarded"
}

variable "route53_zone_id" {
  type        = string
  default     = null
  description = "Route53 hosted zone ID used to create DNS records"
}

variable "create_identity" {
  type        = bool
  default     = true
  description = "Whether to create the SES domain identity and DKIM records"
}

variable "create_mx_record" {
  type        = bool
  default     = true
  description = "Whether to create the Route53 MX record for SES inbound receiving"
}

variable "message_retention_days" {
  type        = number
  default     = 30
  description = "Number of days to keep raw inbound messages in S3"
}

variable "bucket_name" {
  type        = string
  default     = null
  description = "Optional custom S3 bucket name for raw messages"
}

variable "rule_set_name" {
  type        = string
  default     = null
  description = "Name for the SES receipt rule set created by this module. If null, derived from the module id. Ignored when existing_rule_set_name is set"
}

variable "existing_rule_set_name" {
  type        = string
  default     = null
  description = "Name of an existing SES receipt rule set (for example the currently active one) to add the forwarding rule to. When set, no rule set is created and none is activated"
}

variable "activate_rule_set" {
  type        = bool
  default     = false
  description = "Whether to make the rule set created by this module the active one. SES allows one active rule set per account and region; activating deactivates the current one and stops its rules. Leave false if an active rule set already exists. Cannot be combined with existing_rule_set_name"
}


