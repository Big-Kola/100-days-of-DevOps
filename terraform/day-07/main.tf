# Generate a new RSA key pair
resource "tls_private_key" "datacenter-key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Register the public key with AWS
resource "aws_key_pair" "datacenter-kp" {
  key_name   = "datacenter-kp"
  public_key = tls_private_key.datacenter-key.public_key_openssh
}

# Create the EC2 instance
resource "aws_instance" "datacenter-ec2" {
  ami             = "ami-0c101f26f147fa7fd"
  instance_type   = "t2.micro"
  key_name        = aws_key_pair.datacenter-kp.key_name
  security_groups = ["default"]

  tags = {
    Name = "datacenter-ec2"
  }
}
