output "instance_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.app_server.public_ip
}

output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.app_server.id
}

output "ssh_connection_command" {
  description = "Command to connect to the instance"
  value       = "ssh -i ~/.ssh/aws_ec2_key.pem ubuntu@${aws_instance.app_server.public_ip}"
}
