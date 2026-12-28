# Scenario: an SES receipt rule set is already active in this account/region.
#
# The module creates no rule set and activates nothing. It adds its
# forwarding rule to the existing rule set, which stays active.

# Name of the currently active rule set (SES allows one per account/region).
# Alternatively, pass the name directly as a string.
data "aws_ses_active_receipt_rule_set" "current" {}

module "email" {
  source = "../.."

  namespace = "example"
  name      = "email"

  domain_name = "example.com"
  recipients  = ["hello@example.com"]
  forward_to  = ["team@company.com"]

  existing_rule_set_name = data.aws_ses_active_receipt_rule_set.current.rule_set_name
}
