terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "nettracer-prod-tfstate"
    key            = "prod/terraform.tfstate"
    region         = "eu-west-1"
    dynamodb_table = "nettracer-prod-tfstate-locks"
    encrypt        = true
  }
}

provider "aws" {
  region = var.region
}
