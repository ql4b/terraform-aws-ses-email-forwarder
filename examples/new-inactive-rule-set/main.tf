# Scenario: create a separate rule set without activating it (module default).
#
# Nothing in the account changes for mail routing until the rule set is
# activated, either by setting activate_rule_set = true later or manually,
# for example to test the forwarder or to stage a cutover.

module "email" {
  source = "../.."

  namespace = "example"
  name      = "email"

  domain_name = "example.com"
  recipients  = ["hello@example.com"]
  forward_to  = ["team@company.com"]

  # activate_rule_set = false (default)
}
