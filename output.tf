output "loadbalancer_dns" {
   value = aws_lb.myLb.dns_name
}