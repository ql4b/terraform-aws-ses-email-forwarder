data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

locals {
  region          = data.aws_region.current.name
  account_id      = data.aws_caller_identity.current.account_id
  bucket_name     = coalesce(var.bucket_name, "${module.this.id}-inbox")
  create_rule_set = var.existing_rule_set_name == null
  rule_set_name   = coalesce(var.existing_rule_set_name, var.rule_set_name, "${module.this.id}-forwarder")
}
