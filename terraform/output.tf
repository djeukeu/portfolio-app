output "ecr_repo_name" {
  value = aws_ecr_repository.ecr_repo.name
}

output "alb_dns_name" {
  value = aws_lb.ecs_alb.dns_name
}
