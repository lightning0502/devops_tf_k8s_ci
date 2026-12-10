
# synopsis devops-CI
    - 코드 변경 -> push or Pull request -> CI 러너 작동 (Github Actions) -> 이미지 생성 -> AWS 인증(Github OIDC 방식) -> ECR push 완료

    개발자 개발 > Push/RP (단위 구성:기능,Task,..)
            ↓
        Github Actions
                L Terraform fmt/validate/apply
                
                L web docker 이미지 빌드
                L web /health 테스트
                L was python # unit test
                L was docker 이미지 빌드
                L was /health 테스트

                L Github OIDC방식으로 AWS 임시 인증 발급 (pem x) -> CI 끝나면 소멸

                L web 이미지 ECR Push -> 태그변경 -> 상태변화 -> CD작동트리거
                L was 이미지 ECR Push -> 태그변경 -> 상태변화 -> CD작동트리거
                
                L ecr 이미지 등록 최종 확인

# OIDC 처리 부분
    - OpenID Connect -> OAuth 2.0을 기반으로 만든 사용자 인증(Authentication) protocol
    - Github Actions에서 ECR에 push할 때, 단기적(만료 시간 존재) AWS 자격 인증을 발급받은 후 로그인 수행

        Github Actions
            ↓ (Token 발급)
        OIDC Provider
            ↓ (sts:AssumeRoleWithWebIdentity)
        Github Actions CI IAM Role (ECR push 권한 획득)


# 기존과 다른 부분
    1. ./infra/github-actions-oidc.tf 생성
    

# Script
    - 기본 인프라 구성 및 최초 ECR push 등의 초기 작업 ./project.bat deploy : ../deploy-all.bat (초기 작업)
        ㄴ> 01-infra-apply.bat : 인프라 구성
        ㄴ> 02-image-build-push.bat : 도커 이미지 생성 -> push
        ㄴ> 03-secret-sync.bat : 비번, 보안, 시크랏 관리자 세팅
        ㄴ> 04-k8s-deploy.bat : 쿠버네티스 구성 -> CD 저장소에 위치