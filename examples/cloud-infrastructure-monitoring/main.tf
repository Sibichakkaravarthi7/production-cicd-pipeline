terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.0" }
  }
}
variable "region" {
  type = string
  default = "us-east-1"
}
provider "aws" {
  region = var.region
}
resource "aws_vpc" "lab" {
  cidr_block = "10.42.0.0/16"
  enable_dns_support = true
  enable_dns_hostnames = true
  tags = { Name = "portfolio-monitoring-lab" }
}
resource "aws_subnet" "private" {
  vpc_id = aws_vpc.lab.id
  cidr_block = "10.42.1.0/24"
  map_public_ip_on_launch = false
  tags = { Name = "portfolio-private" }
}
resource "aws_default_security_group" "restricted" {
  vpc_id = aws_vpc.lab.id
}
output "vpc_id" { value = aws_vpc.lab.id }
