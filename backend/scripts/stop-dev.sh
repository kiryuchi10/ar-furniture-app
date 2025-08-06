#!/bin/bash

# AR Furniture 백엔드 개발 환경 중지 스크립트

set -e

echo "🛑 AR Furniture 백엔드 개발 환경을 중지합니다..."

# Docker 컨테이너 중지 및 제거
docker-compose -f docker-compose.dev.yml down

echo "✅ 개발 환경이 성공적으로 중지되었습니다!"
echo ""
echo "💡 팁:"
echo "  - 데이터를 유지하면서 중지: docker-compose -f docker-compose.dev.yml stop"
echo "  - 볼륨까지 완전 삭제: docker-compose -f docker-compose.dev.yml down -v"
echo "  - 이미지까지 완전 삭제: docker-compose -f docker-compose.dev.yml down --rmi all -v"