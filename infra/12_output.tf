# EKS 정보
output "aws_region" {
  value = local.default_region 
}
output "cluster_name" {
  value = aws_eks_cluster.main_cluster.name
}
output "cluster_endpoint" {
  value = aws_eks_cluster.main_cluster.endpoint
}
output "kubeconfig_command" {
  value = "aws eks update-kubeconfig --region ${local.default_region } --name ${aws_eks_cluster.main_cluster.name}"
}

# ECR 정보
output "web_ecr_repository_url" {
    # value = aws_ecr_repository.web.repository_url
  value = aws_ecr_repository.ecr_web.repository_url
}
output "was_ecr_repository_url" {
  value = aws_ecr_repository.ecr_was.repository_url
}

# RDS 정보
output "rds_endpoint" {
#   value = aws_db_instance.mysql.address
  value = aws_db_instance.db_instance.address
}
output "rds_port" {
  value = aws_db_instance.db_instance.port
}
output "rds_db_name" {
  value = "dbdbdib"
}

# 비번 -> 시크릿 관리자의 ARN 정보 출력
output "rds_master_secret_arn" {
  description = "RDS 관리자 비밀번호가 저장된 AWS Secrets Manager ARN"
#   value       = try(aws_db_instance.db_instance.master_user_secret[0].secret_arn, null)
  value       = try(one(aws_db_instance.db_instance.master_user_secret).secret_arn, null)

  # 민감 정보이므로 -> 숨김
  sensitive   = true # 마스킹 기능
}