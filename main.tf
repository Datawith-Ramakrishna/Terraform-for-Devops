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

resource "aws_instance" "my_first_server" {
  ami           = "ami-0e872aee57663ae2d"  # Amazon Linux 2023, eu-central-1
  instance_type = "t3.micro"

  tags = {
    Name = "my-first-terraform-server"
  }
}

resource "aws_s3_bucket" "my_first_bucket" {
  bucket = "krishna-terraform-bucket-rk2026"  # must be globally unique, see note below
}


resource "aws_dynamodb_table" "my_first_table" {
  name         = "my-first-terraform-table"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }
}