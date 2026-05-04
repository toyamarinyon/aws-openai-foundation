terraform {
  backend "s3" {
    # Replace these explicit placeholders with your shared state bucket configuration.
    bucket       = "replace-with-terraform-state-bucket"
    key          = "terraform/terraform.tfstate"
    region       = "ap-northeast-1"
    use_lockfile = true
    encrypt      = true
  }
}
