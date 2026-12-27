terraform {
  required_version = ">= 1.5.0"
  backend "s3" {
    bucket       = "stateconfig-mybucket-fresh"
    key          = "dev/terraform.tfstate"
    region       = "ap-south-2"
    encrypt      = true
    use_lockfile = true
  }
}