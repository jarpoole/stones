locals {
  tags = {
    repository = "https://github.com/jarpoole/stones"
  }
}

terraform {
  # 1.15 is the first version whose S3 backend supports `aws login` session credentials
  required_version = ">= 1.15"

  required_providers {
    aws = {
      source = "hashicorp/aws"
      # Bundles aws-sdk-go-v2/config >= 1.32.0, which supports `aws login` session credentials
      version = ">= 6.30"
    }
  }

  backend "s3" {
    bucket       = "jarpoole-terraform"
    key          = "stones"
    region       = "us-east-2"
    use_lockfile = true
  }
}

module "storage" {
  source = "./bucket"
  tags   = local.tags
}

module "github_oidc" {
  source                     = "./github_oidc"
  cloudfront_distribution_id = module.storage.cloudfront_distribution_id
  repo                       = "jarpoole/stones"
  project                    = "stones"
  s3_bucket                  = module.storage.s3_bucket
  account_id                 = "122941220524"
  tags                       = local.tags
}
