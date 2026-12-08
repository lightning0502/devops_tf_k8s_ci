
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