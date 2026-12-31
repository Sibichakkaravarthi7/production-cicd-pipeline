terraform {
  required_version = ">= 1.10, < 2"
  required_providers {
    google = { source = "hashicorp/google", version = "~> 7.0" }
  }

}
variable "project" { type = string }
variable "region" { default = "us-central1" }
provider "google" {
  project = var.project
  region  = var.region
}
