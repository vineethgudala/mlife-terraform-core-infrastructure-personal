# ------------------------------------------------------------------------------
# Shared Logging Bucket
#
# This bucket should be the destination for all s3 bucket access logs within the
# same account.
#
# https://docs.aws.amazon.com/AmazonS3/latest/userguide/enable-server-access-logging.html
# ------------------------------------------------------------------------------
module "s3_logging_bucket" {
  source = "git::https://github.com/mdt-crm-internal/terraform-aws-crm-s3-bucket?ref=v0.11.0"

  required_tags               = local.legacy_required_tags
  additional_tags             = local.default_additional_tags
  data_classification         = 3
  name_suffix                 = "access-logs"
  use_bucket_level_encryption = true

  # Disable logging on this bucket to prevent infinite log loops
  logging = {
    enabled = false
  }

  # Use AES256 encryption. The AWS logging service is not able to log to a
  # bucket with KMS encryption.
  server_side_encryption = {
    algorithm          = "AES256"
    bucket_key_enabled = true
    create_kms_key     = false
  }

  # Allow the s3 logging service to send logs to this bucket from other buckets
  # in the same account.
  bucket_policy_statements = {
    logdelivery = {
      actions = ["s3:PutObject"]

      conditions = {
        account = {
          test     = "StringEquals"
          variable = "aws:SourceAccount"
          values   = [data.aws_caller_identity.current.account_id]
        }
      }

      principals = {
        loggingservice = {
          type        = "Service"
          identifiers = ["logging.s3.amazonaws.com"]
        }
      }
    }
  }
}

# Store the name of the logging bucket in an SSM parameter so the s3 bucket
# module can pull the unique bucket name in each account without hardcoding the
# bucket in modules or environment repositories.
resource "aws_ssm_parameter" "s3_logging_bucket_name" {
  name           = "s3_access_log_bucket_name"
  type           = "String"
  insecure_value = module.s3_logging_bucket.s3_bucket_name

  tags = merge(
    local.default_additional_tags,
    local.legacy_required_tags,
  )
}
