  # 베이스 이미지
  FROM python:3.14.0-slim


  # custom environment (기초 구성?)
    # PYTHONDONTWRITEBYTECODE : import 처리할 때, 캐시 생성하지 말아라
    # PYTHONDONTWRITEBYTECODE : 파이썬 표준 출력 및 오류를 버퍼에 저장하지말고 출력하라
  ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1


  # 워킹 디렉토리 지정(컨테이너 특정 경로)
  # WORKDIR /code
  WORKDIR /app


  # 웹개발시, 사용했던 패키지 목록 파일 카피 리스트
  COPY requirements.txt .


  # 패키지 설치
  RUN pip install --no-cache-dir --upgrade -r requirements.txt


  # 전체 파일을 복사하는 듯.
  # COPY ./app /code/app
  # COPY . . + .dockerignore (오류뜨는디 이거 문법 확인해봐야함)
  COPY app.py .

  # 서버에서 가동하기 때문에 사전 조치가 필요함
  EXPOSE 8000

  # 서버 가동 -> 도커-컴포즈에서 처리
  CMD [ "uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000" ]