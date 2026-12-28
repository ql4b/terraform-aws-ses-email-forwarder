# Minimal deployable example: creates the inbox bucket, forwarder Lambda,
# and a rule set with the forwarding rule. No DNS, no domain identity, and
# the rule set is not activated, so nothing in the account changes for mail
# routing. Used by the integration tests.
#
# To receive mail, also set create_identity/route53_zone_id for DNS and either
# activate_rule_set = true or existing_rule_set_name (see the other examples).

provider "aws" {
  region = "eu-west-1"
}

module "email" {
  source = "../.."

  namespace = "example"
  name      = "basic"

  domain_name = "example.com"
  recipients  = ["hello@example.com"]
  forward_to  = ["team@company.com"]

  create_identity  = false
  create_mx_record = false
}

output "rule_set_name" {
  value = module.email.ses_rule_set_name
}

output "bucket_name" {
  value = module.email.bucket_name
}
