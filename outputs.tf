output "target_public_ip" {
  description = "IP publico do alvo para escanear com o OpenVAS/Nmap no Kali"
  value       = aws_instance.vuln_target.public_ip
}

output "target_private_ip" {
  description = "IP privado da instancia alvo dentro da VPC"
  value       = aws_instance.vuln_target.private_ip
}

output "authorized_analyst_ip" {
  description = "Seu IP publico autorizado no Security Group"
  value       = var.analyst_public_ip
}

output "exposed_services_summary" {
  description = "Lista de servicos e portas vulneraveis provisionadas no alvo"
  value = {
    ftp_anonymous = "ftp://${aws_instance.vuln_target.public_ip}:21"
    ssh_service   = "${aws_instance.vuln_target.public_ip}:22"
    dvwa_http     = "http://${aws_instance.vuln_target.public_ip}:80"
    nginx_https   = "https://${aws_instance.vuln_target.public_ip}:443"
    juice_shop    = "http://${aws_instance.vuln_target.public_ip}:3000"
  }
}
