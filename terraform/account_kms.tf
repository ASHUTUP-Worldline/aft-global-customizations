# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# This AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

module "account_kms_cmk_region1" {
  source = "./modules/account_kms_cmk"

  providers = {
    aws = aws.region1
  }
}

module "account_kms_cmk_region2" {
  source = "./modules/account_kms_cmk"

  providers = {
    aws = aws.region2
  }
}
