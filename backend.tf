terraform {
  backend "s3" {
    key          = "terraform/terraform.tfstate"
    region       = "ap-northeast-1"
    use_lockfile = true
    encrypt      = true
  }
}
