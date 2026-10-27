resource "aws_instance" "optional" {
  count         = var.enable_ec2_test_instance ? 1 : 0
  ami           = data.aws_ami.amazon_linux[0].id
  instance_type = var.ec2_instance_type

  vpc_security_group_ids = [aws_security_group.app.id]
  iam_instance_profile   = aws_iam_instance_profile.app[0].name

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
  }

  tags = merge(local.common_tags, {
    Name = local.resource_names.ec2_instance
  })
}
