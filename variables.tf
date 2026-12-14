variable "aws_region" {
  description = "Regiao da AWS onde a infraestrutura sera provisionada"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefixo utilizado para nomear os recursos do laboratorio"
  type        = string
  default     = "aws-security-audit-lab"
}

variable "vpc_cidr" {
  description = "Bloco CIDR principal da VPC"
  type        = string
  default     = "10.60.0.0/16"
}

variable "public_subnet_cidr" {
  description = "Bloco CIDR da sub-rede publica (onde ficara o alvo)"
  type        = string
  default     = "10.60.1.0/24"
}

variable "private_subnet_cidr" {
  description = "Bloco CIDR da sub-rede privada (reservada para expansoes)"
  type        = string
  default     = "10.60.2.0/24"
}

variable "availability_zone" {
  description = "Zona de disponibilidade na regiao escolhida"
  type        = string
  default     = "us-east-1a"
}

variable "instance_type" {
  description = "Tipo da instancia EC2 alvo (t3.small recomendado para rodar Docker + Nginx)"
  type        = string
  default     = "t3.small"
}

variable "root_volume_size" {
  description = "Tamanho do disco raiz da instancia EC2 em GB"
  type        = number
  default     = 20
}
variable "analyst_public_ip" {
  description = "Seu IP publico residencial com /32 (ex: 73.120.45.10/32)"
  type        = string
}
