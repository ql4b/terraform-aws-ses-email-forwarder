# Unit tests for terraform-aws-ses-email-forwarder.
# These run with `command = plan` and a mocked provider: no real resources.

mock_provider "aws" {
  mock_data "aws_region" {
    defaults = {
      name = "eu-west-1"
    }
  }
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }
}

variables {
  namespace   = "test"
  name        = "email"
  domain_name = "example.com"
  recipients  = ["hello@example.com"]
  forward_to  = ["team@company.com"]
}

# --- Rule set: default creates it but does not activate it ---

run "default_creates_inactive_rule_set" {
  command = plan

  assert {
    condition     = length(aws_ses_receipt_rule_set.this) == 1
    error_message = "Default should create a rule set"
  }

  assert {
    condition     = length(aws_ses_active_receipt_rule_set.this) == 0
    error_message = "Default must not activate the rule set (would deactivate an existing active one)"
  }

  assert {
    condition     = aws_ses_receipt_rule.forward.rule_set_name == "test-email-forwarder"
    error_message = "Rule should be added to the module-created rule set"
  }
}

run "activate_rule_set_activates_created_set" {
  command = plan

  variables {
    activate_rule_set = true
  }

  assert {
    condition     = length(aws_ses_active_receipt_rule_set.this) == 1
    error_message = "activate_rule_set = true should create the activation"
  }
}

run "custom_rule_set_name" {
  command = plan

  variables {
    rule_set_name = "custom-set"
  }

  assert {
    condition     = aws_ses_receipt_rule.forward.rule_set_name == "custom-set"
    error_message = "rule_set_name should name the created rule set"
  }
}

run "existing_rule_set_creates_and_activates_nothing" {
  command = plan

  variables {
    existing_rule_set_name = "already-active"
  }

  assert {
    condition     = length(aws_ses_receipt_rule_set.this) == 0
    error_message = "existing_rule_set_name must not create a rule set"
  }

  assert {
    condition     = length(aws_ses_active_receipt_rule_set.this) == 0
    error_message = "existing_rule_set_name must not activate anything"
  }

  assert {
    condition     = aws_ses_receipt_rule.forward.rule_set_name == "already-active"
    error_message = "Rule should be added to the existing rule set"
  }
}

run "existing_rule_set_with_activate_is_rejected" {
  command = plan

  variables {
    existing_rule_set_name = "already-active"
    activate_rule_set      = true
  }

  expect_failures = [aws_ses_receipt_rule.forward]
}

# --- Identity and DNS ---

run "identity_created_by_default" {
  command = plan

  assert {
    condition     = length(aws_ses_domain_identity.this) == 1
    error_message = "Identity should be created by default"
  }
}

run "identity_disabled" {
  command = plan

  variables {
    create_identity = false
  }

  assert {
    condition     = length(aws_ses_domain_identity.this) == 0 && length(aws_ses_domain_dkim.this) == 0
    error_message = "create_identity = false should skip identity and DKIM"
  }
}

run "no_dns_records_without_zone" {
  command = plan

  assert {
    condition     = length(aws_route53_record.mx) == 0 && length(aws_route53_record.ses_verification) == 0
    error_message = "No Route53 records without route53_zone_id"
  }
}

run "mx_record_with_zone" {
  command = plan

  variables {
    route53_zone_id = "Z123456789"
  }

  assert {
    condition     = length(aws_route53_record.mx) == 1
    error_message = "MX record should be created when a zone is given"
  }

  assert {
    condition     = contains(aws_route53_record.mx[0].records, "10 inbound-smtp.eu-west-1.amazonaws.com")
    error_message = "MX should point at the regional SES inbound endpoint"
  }
}

# --- Storage ---

run "default_bucket_name" {
  command = plan

  assert {
    condition     = aws_s3_bucket.inbox.bucket == "test-email-inbox"
    error_message = "Default bucket name should derive from the module id"
  }
}

run "custom_bucket_name" {
  command = plan

  variables {
    bucket_name = "my-inbox"
  }

  assert {
    condition     = aws_s3_bucket.inbox.bucket == "my-inbox"
    error_message = "bucket_name should override the default"
  }
}
