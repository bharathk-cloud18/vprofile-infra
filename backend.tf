
terraform {
  backend "s3" {
    bucket  = "git-ops-terraform"
    key     = "vprofile-eks/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}
terraform {
  backend "s3" {
    bucket  = "git-ops-terraform"
    key     = "vprofile-eks/terraform.tfstate"
    region  = "sa-east-1"
    encrypt = true
  }
}
