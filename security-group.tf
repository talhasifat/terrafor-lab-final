resource "aws_security_group" "app" {
  name        = local.resource_names.security_group
  description = "Application security group; HTTPS ingress is opt-in by CIDR."
  vpc_id      = data.aws_vpc.default.id
  tags        = local.common_tags

  dynamic "ingress" {
    for_each = var.allowed_cidr_blocks

    content {
      description = "Allow HTTPS from an explicitly configured CIDR."
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  egress {
    description = "Allow outbound IPv4 traffic."
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
