# 공식 이미지 다운
FROM nginx:stable-alpine

# 설정파일 복사
COPY nginx.conf /etc/nginx/nginx.conf
COPY index.html /usr/share/nginx/html/index.html

# 포트 지정
EXPOSE 80

HEALTHCHECK --interval=30s --timeout=30s --start-period=5s --retries=3 CMD wget -qO- http://127.0.0.1/health || exit 1