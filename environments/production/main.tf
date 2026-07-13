terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
    backend "s3" {
    bucket         = "visqua-terraform-state-rk2026"
    key            = "dev/terraform.tfstate"
    region         = "eu-central-1"
    dynamodb_table = "visqua-terraform-locks"
    encrypt        = true
  }
}

provider "aws" {
  region = "eu-central-1"
}

module "dev_infra" {
  source = "../../modules/my_app_infra_module"

  project_name  = "visqua"
  environment   = "production"
  ami_id        = "ami-0e872aee57663ae2d"
  instance_type = "t3.micro"
  bucket_suffix = "rk2026-prd"
}