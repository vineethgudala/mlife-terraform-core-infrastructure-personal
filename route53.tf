# ------------------------------------------------------------------------------
# AssociateVPCWithHostedZone authorization
# ------------------------------------------------------------------------------
# Authorize the Ops VPC to associate with this hosted zone
# This authorization should be removed once the association is created so that
# any future re-associations are also re-authorized.
# ------------------------------------------------------------------------------
# cvg-ops-mdt:LZ-DefaultVPC - EU Region
resource "aws_route53_vpc_association_authorization" "ops" {
  vpc_id  = "vpc-0b42c5a7fddd5ec4c"
  zone_id = data.aws_route53_zone.internal.id
}
# Configure the association between the MLife EU VPC and the MLife ops jfrog private hosted 
# zone. This should allow any resources in MLife EU to resolve the Artifactory DNS records
resource "aws_route53_zone_association" "ops_jfrog" {
  vpc_id  = data.aws_vpc.default.id
  zone_id = "Z04794772682V9DUMYTLH" # cvg-ops-mdt:pe.jfrog.io
}