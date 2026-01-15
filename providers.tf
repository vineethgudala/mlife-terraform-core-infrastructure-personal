terraform {
  required_version = ">= 1.3, < 2.0"

  backend "s3" {
    bucket         = "mlife-tfdr-us-east-1-ops-tfinit-6078-s3"
    key            = "mlife-terraform-core-infrastructure/eu/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    kms_key_id     = "arn:aws:kms:us-east-1:050061447862:alias/mlife-tfdr-us-east-1-ops-tfinit-a6e5-key"
    dynamodb_table = "mlife-tfdr-us-east-1-ops-tfinit-b4b2-dynamodb"
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 4.9.0, < 5"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "< 5"
    }
  }
}

provider "aws" {
  region = "eu-central-1"

  assume_role {
    role_arn     = "arn:aws:iam::585522864977:role/CRHFTerraformDeploymentRole"
    session_name = "mlife-terraform-core-infrastructure"
  }

  ignore_tags {
    keys = ["EC2State", "OSType", "dnsHostname", "PatchGroupOrigin", "OpsMonitoring"]
  }
}
provider "aws" {
  region = "eu-central-1"
  alias  = "carelink-eu"

  assume_role {
    role_arn     = "arn:aws:iam::856808036603:role/CRHFTerraformDeploymentRole"
    session_name = "mlife-terraform-core-infrastructure"
  }

  ignore_tags {
    keys = ["EC2State", "OSType", "dnsHostname", "PatchGroupOrigin", "OpsMonitoring"]
  }
}
