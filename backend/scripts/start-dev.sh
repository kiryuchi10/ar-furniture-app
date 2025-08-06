#!/bin/bash

# AR Furniture 백엔드 개발 환경 시작 스크립트

set -e

echo "🚀 AR Furniture 백엔드 개발 환경을 시작합니다..."

# 환경 변수 파일 확인
if [ ! -f .env ]; then
    echo "📝 .env 파일이 없습니다. .env.example을 복사합니다..."
    cp .env.example .env
    echo "⚠️  .env 파일을 확인하고 필요한 설정을 수정하세요."
fi

# SSL 인증서 생성 (개발용)
if [ ! -f nginx/ssl/cert.pem ]; then
    echo "🔐 개발용 SSL 인증서를 생성합니다..."
    mkdir -p nginx/ssl
    cd nginx/ssl
    chmod +x generate-certs.sh
    ./generate-certs.sh
    cd ../..
fi

# Docker 이미지 빌드 및 컨테이너 시작
echo "🐳 Docker 컨테이너를 시작합니다..."
docker-compose -f docker-compose.dev.yml up --build -d

# 서비스 상태 확인
echo "⏳ 서비스가 시작될 때까지 대기합니다..."
sleep 10

# 헬스체크
echo "🏥 서비스 상태를 확인합니다..."
curl -f http://localhost:8000/health || echo "❌ API 서버 헬스체크 실패"

echo ""
echo "✅ 개발 환경이 성공적으로 시작되었습니다!"
echo ""
echo "📋 서비스 접속 정보:"
echo "  - API 서버: http://localhost:8000"
echo "  - API 문서: http://localhost:8000/docs"
echo "  - PostgreSQL: localhost:5434"
echo "  - Redis: localhost:6381"
echo "  - pgAdmin: http://localhost:5050 (admin@arfurniture.com / admin123)"
echo "  - Redis Commander: http://localhost:8081"
echo ""
echo "🛑 개발 환경을 중지하려면: ./scripts/stop-dev.sh"
echo "📊 로그를 확인하려면: docker-compose -f docker-compose.dev.yml logs -f"