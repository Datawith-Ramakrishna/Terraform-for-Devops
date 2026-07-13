terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-central-1"
}

module "dev_infra" {
  source = "../../modules/my_app_infra_module"

  project_name  = "visqua"
  environment   = "dev"
  ami_id        = "ami-0e872aee57663ae2d"
  instance_type = "t3.micro"
  bucket_suffix = "rk2026"
}