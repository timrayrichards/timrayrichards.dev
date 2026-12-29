terraform {
  backend "s3" {
    bucket       = "timrayrichards-tfstate-6442d95e1400fab20fc066237c"
    key          = "bootstrap/terraform.tfstate"
    region       = "us-east-2"
    encrypt      = true
    use_lockfile = true
  }
}
