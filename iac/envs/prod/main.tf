# Kestrel Freight (FICTIONAL) - platform-prod storage. Plan only; never applied.
terraform {
  required_version = ">= 1.12.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region                      = "eu-west-2"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
}

module "customs_documents" {
  source         = "../../modules/kestrel-storage"
  name           = "kestrel-prod-customs-documents"
  classification = "confidential"
  owner          = "platform-team"
  key_admin      = "arn:aws:iam::111122223333:role/kestrel-security-admin"
  key_user       = "arn:aws:iam::111122223333:role/shipment-api"
}

module "delivery_photos" {
  source         = "../../modules/kestrel-storage"
  name           = "kestrel-prod-delivery-photos"
  classification = "confidential"
  owner          = "platform-team"
  key_admin      = "arn:aws:iam::111122223333:role/kestrel-security-admin"
  key_user       = "arn:aws:iam::111122223333:role/driver-gateway"
  expire_days    = 365 # one year after delivery (Section 15); legal hold during a claim
}
