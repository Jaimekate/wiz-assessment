terraform {
  backend "s3" {
    bucket         = "tf-state-053414412653"
    key            = "infra-personal/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}
