# Busca a AMI oficial mais recente do Ubuntu 22.04 LTS
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# Instancia EC2 Alvo Vulneravel
resource "aws_instance" "vuln_target" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.vuln_target_sg.id]

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = "gp3"
  }

  # Provisiona servicos e aplicacoes vulneraveis (Portas 21, 22, 80, 443, 3000)
  user_data = <<-EOF
              #!/bin/bash
              export DEBIAN_FRONTEND=noninteractive
              apt-get update -y
              apt-get install -y docker.io openssh-server vsftpd nginx openssl

              # Ativa servicos de rede (Portas 21 e 22)
              systemctl enable docker ssh vsftpd nginx
              systemctl start docker ssh vsftpd

              # Habilita FTP anonimo para deteccao no OpenVAS/Nmap (Porta 21)
              sed -i 's/anonymous_enable=NO/anonymous_enable=YES/g' /etc/vsftpd.conf
              systemctl restart vsftpd

              # Gera certificado SSL autoassinado para auditoria TLS/HTTPS (Porta 443)
              mkdir -p /etc/nginx/ssl
              openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
                -keyout /etc/nginx/ssl/selfsigned.key \
                -out /etc/nginx/ssl/selfsigned.crt \
                -subj "/C=US/ST=MA/L=Boston/O=AuditLab/CN=target.audit.local"

              # Configura Nginx na Porta 443 fazendo proxy reverso para o Juice Shop
              cat << 'NGINX' > /etc/nginx/sites-available/default
              server {
                  listen 443 ssl;
                  server_name _;
                  ssl_certificate /etc/nginx/ssl/selfsigned.crt;
                  ssl_certificate_key /etc/nginx/ssl/selfsigned.key;

                  location / {
                      proxy_pass http://127.0.0.1:3000;
                      proxy_set_header Host $host;
                  }
              }
              NGINX
              systemctl restart nginx

              # 1. DVWA (Damn Vulnerable Web Application) na Porta 80
              docker run -d --restart always -p 80:80 vulnerables/web-dvwa

              # 2. OWASP Juice Shop na Porta 3000 (tambem exposto via HTTPS 443)
              docker run -d --restart always -p 3000:3000 bkimminich/juice-shop
              EOF

  tags = {
    Name = "${var.project_name}-target-ec2"
  }
}
