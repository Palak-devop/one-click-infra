# AMI Lookup for Ubuntu 22.04 LTS
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Generate a unique TLS private key for SSH access
resource "tls_private_key" "ssh" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# AWS Key Pair using the generated public key
resource "aws_key_pair" "main" {
  key_name   = "demo-key-${random_id.bucket_suffix.hex}"
  public_key = tls_private_key.ssh.public_key_openssh
}

# Save the private key locally for use by Ansible and Jenkins
resource "local_file" "private_key" {
  content         = tls_private_key.ssh.private_key_pem
  filename        = "${path.module}/demo-key.pem"
  file_permission = "0600"
}

# Bastion Host (Public Subnet 1)
resource "aws_instance" "bastion" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.bastion_instance_type
  subnet_id                   = aws_subnet.public_1.id
  vpc_security_group_ids      = [aws_security_group.bastion.id]
  key_name                    = aws_key_pair.main.key_name
  associate_public_ip_address = true

  tags = {
    Name = "Bastion Host"
  }
}

# App Server 1 (Private Subnet 1)
resource "aws_instance" "app_1" {
  ami                  = data.aws_ami.ubuntu.id
  instance_type        = var.app_instance_type
  subnet_id            = aws_subnet.private_1.id
  vpc_security_group_ids = [aws_security_group.app.id]
  key_name             = aws_key_pair.main.key_name
  iam_instance_profile = aws_iam_instance_profile.app_profile.name

  tags = {
    Name = "Grafana-VM-Server-1"
  }
}

# App Server 2 (Private Subnet 2)
resource "aws_instance" "app_2" {
  ami                  = data.aws_ami.ubuntu.id
  instance_type        = var.app_instance_type
  subnet_id            = aws_subnet.private_2.id
  vpc_security_group_ids = [aws_security_group.app.id]
  key_name             = aws_key_pair.main.key_name
  iam_instance_profile = aws_iam_instance_profile.app_profile.name

  tags = {
    Name = "Grafana-VM-Server-2"
  }
}
