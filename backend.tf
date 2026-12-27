terraform {
 backend "s3" {
    bucket = "stateconfig-mybucket-fresh"
    key    = "dev/terraform.tfstate"
    region = "ap-south-2"
    encrypt = true
    use_lockfile = true
  }
  }