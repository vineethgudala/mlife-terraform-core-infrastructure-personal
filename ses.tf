resource "aws_ses_email_identity" "ses_eu_email_identity_streaming" {
  email = "dl.titans-datastreamingops@medtronic.com"
}
resource "aws_ses_email_identity" "ses_eu_email_identity_cloud_infra" {
  email = "dl.mlifecloudinfraalerts@medtronic.com"
}
resource "aws_ses_email_identity" "ses_eu_email_identity_BPSIT" {
  email = "dl.BPSIT-SUPPORT@medtronic.com"
}
