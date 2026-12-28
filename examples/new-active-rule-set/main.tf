# Scenario: no active SES receipt rule set exists in this account/region.
#
# The module creates its own rule set and makes it the active one.
# WARNING: if another rule set is already active here, it is deactivated
# and its rules stop processing mail. Use ../existing-active-rule-set instead.

module "email" {
  source = "../.."

  namespace = "example"
  name      = "email"

  domain_name = "example.com"
  recipients  = ["hello@example.com"]
  forward_to  = ["team@company.com"]

  activate_rule_set = true
}
