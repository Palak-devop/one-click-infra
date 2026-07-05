# Bastion Security Group
resource "aws_security_group" "bastion" {
  name        = "bastion-sg"
  description = "Allow SSH to Bastion from anywhere"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH access from anywhere"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = {
    Name = "Bastion-SG"
  }
}

# Public ALB Security Group
resource "aws_security_group" "alb" {
  name        = "alb-sg"
  description = "Allow HTTP/HTTPS traffic to ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP access from internet"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = {
    Name = "ALB-SG"
  }
}

# App Servers Security Group (Grafana + VictoriaMetrics)
resource "aws_security_group" "app" {
  name        = "app-sg"
  description = "Security group for unified Grafana & VictoriaMetrics instances"
  vpc_id      = aws_vpc.main.id

  # SSH access from Bastion
  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
    description     = "SSH access from Bastion Host"
  }

  # Grafana access from ALB
  ingress {
    from_port       = 3000
    to_port         = 3000
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
    description     = "HTTP access from ALB to Grafana"
  }

  # Cross-node VictoriaMetrics communication (vminsert -> vmstorage and vmselect -> vmstorage)
  ingress {
    from_port = 8400
    to_port   = 8401
    protocol  = "tcp"
    self      = true
    description = "Cross-node VictoriaMetrics storage communication (8400, 8401)"
  }

  # Local HTTP/API status ports for VictoriaMetrics cluster
  ingress {
    from_port = 8480
    to_port   = 8482
    protocol  = "tcp"
    self      = true
    description = "VictoriaMetrics HTTP API communication (8480, 8481, 8482)"
  }

  # Nginx / VictoriaMetrics direct port (8428)
  ingress {
    from_port   = 8428
    to_port     = 8428
    protocol    = "tcp"
    self        = true
    description = "Access to local Nginx VictoriaMetrics proxy"
  }

  # Let's also allow Grafana to talk to local/remote VictoriaMetrics query ports
  # Since Grafana is on the same app instances, local access is on localhost, 
  # but if Grafana 1 wants to query VM 2 (or vice versa), we allow 8481 and 8428 from self
  # Already covered by self rules above.

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = {
    Name = "App-SG"
  }
}
