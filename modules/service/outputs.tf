output "load_balancer_dns_name" {
  value = aws_lb.this.dns_name
}

output "desired_count" {
  value = var.desired_count
}

output "cluster_name" {
  value = aws_ecs_cluster.this.name
}
