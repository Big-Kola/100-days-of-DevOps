data "aws_instance" "ec2" {
  filter {
    name   = "tag:Name"
    values = ["xfusion-ec2"]
  }
}

resource "aws_ami_from_instance" "xfusion-ec2-ami" {
  name               = "xfusion-ec2-ami"
  source_instance_id = data.aws_instance.ec2.id

  tags = {
    Name = "xfusion-ec2-ami"
  }
}
