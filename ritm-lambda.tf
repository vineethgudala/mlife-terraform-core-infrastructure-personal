# ------------------------------------------------------------------------------
# Lambda function to create RITM tickets in Service now
# Used evertime a App Registration is created
#
# These tickets are used by IT to log when an App registration is created
#
# #TODO: Add overview on deisgn and arch
# ------------------------------------------------------------------------------

module "ritm_ticket_lambda-eu" {
  source = "git::https://github.com/mdt-crm-internal/terraform-aws-crm-lambda?ref=v0.14.0"

  ##HOWTO Package:
  # https://docs.aws.amazon.com/lambda/latest/dg/python-package.html#python-package-create-dependencies
  # Read: Creating a .zip deployment package with dependencies

  # Standard Inputs
  runtime          = "python3.9"
  handler          = "ritm_lambda.lambda_handler"
  package_type     = "Zip"
  filename         = "../functions/ritm_lambda_prod/my_deployment_package.zip"
  source_code_hash = filebase64sha256("../functions/ritm_lambda_prod/my_deployment_package.zip")
  description      = "EU Prod - Service Now RITM Request"
  required_tags    = local.legacy_required_tags
  timeout          = 600

  lambda_function_environment_variables = {
    SECRET_NAME = "${module.service_now_secret-eu.secret_arn}",
    DEBUG       = "true",
    EMAIL_ARN   = "arn:aws:ses:${local.dev_region}:${local.dev_account_id}:identity/crhfcloud.com"
  }
  # Function Triggers
  #TODO
  triggers = {
    eventbridge = [
      {
        description = "Register app-registrations in SNOW"
        name        = "secret-changes"

        event_pattern = {
          source = [
            "aws.secretsmanager",
          ]

          detail-type = [
            "AWS API Call via CloudTrail",
          ]
          detail = {
            eventSource = [
              "secretsmanager.amazonaws.com",
            ]
            eventName = [
              "CreateSecret"
            ]
            responseElements = {
              "arn" = [
                {
                  prefix = "arn:aws:secretsmanager:${local.dev_region}:${data.aws_caller_identity.current.account_id}:secret:app-registrations/"
                }
              ]
            }
          }
        }
      }
    ]
  }

  # IAM Role Policies
  lambda_role_policies = {
    getSecretValue = {
      actions = [
        "secretsmanager:GetSecretValue",
        "secretsmanager:DescribeSecret"
      ]
      resources = [
        "${module.service_now_secret-eu.secret_arn}"
      ]
    },
    sendEmail = {
      actions = [
        "ses:SendEmail",
        "ses:SendRawEmail"
      ]
      resources = [
        "*",
        "arn:aws:ses:${local.dev_region}:${local.dev_account_id}:identity/crhfcloud.com"
      ]
    },
    describeSecretValue = {
      actions = ["secretsmanager:DescribeSecret"]
      resources = [
        "arn:aws:secretsmanager:${local.region}:${local.account_id}:secret:*"
      ]
    },
    createLoggingGroup = {
      actions = ["logs:CreateLogGroup"]
      resources = [
        "arh:aws:logs:${local.region}:${local.account_id}:*",
      ]
    },
    writeLogs = {
      actions = [
        "logs:CreateLogStream",
        "logs:PutLogEvents",
      ]
      resources = [
        "arn:aws:logs:${local.region}:${local.account_id}:log-group:/aws/lambda/ritm-lambda:*",
      ]
    },
    decryptKMS = {
      actions = [
        "kms:Decrypt",
        "kms:DescribeKey"
      ]
      resources = [
        "arn:aws:kms:${local.region}:${local.account_id}:key/${module.mlife_architects_key.kms_key_id}"
      ]
    }
  }
}


# ------------------------------------------------------------------------------
# Sevice Now API Credentials - Secrets
# ------------------------------------------------------------------------------

module "service_now_secret-eu" {
  source = "git::https://github.com/mdt-crm-internal/terraform-aws-crm-secrets-manager?ref=v0.3.0"

  description   = "Secret to store Service Now credentials"
  kms_key_id    = module.mlife_architects_key.kms_key_id
  name_suffix   = "snow"
  required_tags = local.legacy_required_tags
  additional_tags = {
    TerraformProvider = "Service Now"
  }

  resource_policy_statements = {
    SecretOwner = {
      actions   = ["secretsmanager:*"]
      resources = ["*"]
      principals = {
        AWS = [
          "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        ]
      }
    }
    SecretManagers = {
      actions = [
        "secretsmanager:DescribeSecret",
        "secretsmanager:PutSecretValue",
        "secretsmanager:GetSecretValue",
      ]
      resources = ["*"]
      principals = {
        AWS = concat(
          tolist(data.aws_iam_roles.infra_engineer_sso.arns),
        )
      }
    }
  }
}