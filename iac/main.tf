terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

variable "region" {
  description = "Region de AWS donde se crea el entorno"
  type        = string
  default     = "us-east-1"
}

variable "puerto" {
  description = "Puerto en el que el sitio queda publicado"
  type        = number
  default     = 80
}

variable "repo" {
  description = "Repositorio con el Dockerfile y el docker-compose.yml del sitio"
  type        = string
  default     = "https://github.com/sgalvez-byte/ClaseGTN.git"
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Curso    = "GTN"
      Equipo   = "peregal"
      Proyecto = "clasegtn"
      Ambiente = "lab06"
    }
  }
}

data "aws_ami" "debian" {
  most_recent = true
  owners      = ["136693071363"] # Debian oficial

  filter {
    name   = "name"
    values = ["debian-12-amd64-*"]
  }
}

resource "aws_security_group" "web" {
  name        = "clasegtn-iac"
  description = "Solo HTTP hacia el sitio; sin SSH abierto"

  ingress {
    description = "HTTP del sitio"
    from_port   = var.puerto
    to_port     = var.puerto
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Salida para instalar Docker y clonar el repo"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "web" {
  ami                    = data.aws_ami.debian.id
  instance_type          = "t3.micro"
  key_name               = "vockey"
  vpc_security_group_ids = [aws_security_group.web.id]

  tags = { Name = "clasegtn-iac" }

  user_data = <<-EOF
    #!/bin/bash
    set -e
    apt-get update
    apt-get install -y git
    curl -fsSL https://get.docker.com | sh
    git clone ${var.repo} /opt/app
    cd /opt/app
    docker compose up -d --build
  EOF
}

output "url" {
  value = "http://${aws_instance.web.public_ip}:${var.puerto}"
}
