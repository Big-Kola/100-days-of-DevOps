resource "aws_vpc" "nautilus-vpc" {
  cidr_block       = "10.0.0.0/16"
  instance_tenancy = "default"

  tags = {
    Name = "nautilus-vpc"
  }
}
