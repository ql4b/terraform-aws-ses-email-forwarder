# Domain Identity
resource "aws_ses_domain_identity" "this" {
  count  = var.create_identity ? 1 : 0
  domain = var.domain_name
}

resource "aws_ses_domain_dkim" "this" {
  count  = var.create_identity ? 1 : 0
  domain = aws_ses_domain_identity.this[0].domain
}

resource "aws_route53_record" "ses_verification" {
  count   = var.create_identity && var.route53_zone_id != null ? 1 : 0
  zone_id = var.route53_zone_id
  name    = "_amazonses.${var.domain_name}"
  type    = "TXT"
  ttl     = 1800
  records = [aws_ses_domain_identity.this[0].verification_token]
}

resource "aws_route53_record" "ses_dkim" {
  count   = var.create_identity && var.route53_zone_id != null ? 3 : 0
  zone_id = var.route53_zone_id
  name    = "${aws_ses_domain_dkim.this[0].dkim_tokens[count.index]}._domainkey.${var.domain_name}"
  type    = "CNAME"
  ttl     = 1800
  records = ["${aws_ses_domain_dkim.this[0].dkim_tokens[count.index]}.dkim.amazonses.com"]
}



# Receipt Rule Set
#
# SES allows only ONE active receipt rule set per account and region.
# Activating a rule set silently deactivates the current one, which stops
# its rules from processing mail. Activation is therefore opt-in
# (var.activate_rule_set), and the module can add its rule to an existing
# rule set instead of creating a new one (var.existing_rule_set_name).
resource "aws_ses_receipt_rule_set" "this" {
  count         = local.create_rule_set ? 1 : 0
  rule_set_name = local.rule_set_name
}

resource "aws_ses_active_receipt_rule_set" "this" {
  count         = local.create_rule_set && var.activate_rule_set ? 1 : 0
  rule_set_name = local.rule_set_name

  depends_on = [aws_ses_receipt_rule_set.this]
}

# Receipt Rule: store in S3 then invoke Lambda forwarder
resource "aws_ses_receipt_rule" "forward" {
  name          = "${module.this.id}-forward"
  rule_set_name = local.rule_set_name
  recipients    = var.recipients
  enabled       = true
  scan_enabled  = true

  s3_action {
    bucket_name = aws_s3_bucket.inbox.id
    position    = 1
  }

  lambda_action {
    function_arn    = module.forwarder.function_arn
    invocation_type = "Event"
    position        = 2
  }

  depends_on = [
    aws_ses_receipt_rule_set.this,
    aws_s3_bucket_policy.inbox,
    aws_lambda_permission.ses
  ]

  lifecycle {
    precondition {
      condition     = var.existing_rule_set_name == null || !var.activate_rule_set
      error_message = "activate_rule_set only applies to a rule set created by this module; it cannot be combined with existing_rule_set_name."
    }
  }
}
