aws_region   = "ap-southeast-1"
environment  = "dev"
project_name = "ai-cp2-12-sun"

github_owner_id         = "30040387"   # 보안유지
github_ci_repository_id = "1488025484" # 보안유지
github_owner            = "lightning0502"
github_ci_repository    = "devops_tf_k8s_ci"
github_ci_branch        = "main"

create_github_oidc_provider = false # 1회 발급하면, false 수정함
enable_github_actions_ci    = true