#!/bin/bash

# AR 가구 앱 개발 환경 설정 스크립트

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 로그 함수
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# OS 감지
detect_os() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        echo "macos"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        echo "linux"
    else
        echo "unknown"
    fi
}

# Docker 설치 확인
check_docker() {
    log_info "Docker 설치 상태 확인 중..."
    
    if ! command -v docker &> /dev/null; then
        log_error "Docker가 설치되지 않았습니다."
        log_info "Docker Desktop을 설치해주세요: https://www.docker.com/products/docker-desktop"
        exit 1
    fi
    
    if ! docker info &> /dev/null; then
        log_error "Docker가 실행되지 않고 있습니다."
        log_info "Docker Desktop을 시작해주세요."
        exit 1
    fi
    
    log_success "Docker가 정상적으로 설치되고 실행 중입니다."
}

# Git 설정 확인
check_git() {
    log_info "Git 설정 확인 중..."
    
    if ! command -v git &> /dev/null; then
        log_error "Git이 설치되지 않았습니다."
        exit 1
    fi
    
    log_success "Git이 설치되어 있습니다."
}

# Xcode 설치 확인 (macOS만)
check_xcode() {
    local os=$(detect_os)
    
    if [[ "$os" == "macos" ]]; then
        log_info "Xcode 설치 상태 확인 중..."
        
        if ! command -v xcodebuild &> /dev/null; then
            log_warning "Xcode가 설치되지 않았습니다."
            log_info "App Store에서 Xcode를 설치해주세요."
        else
            local xcode_version=$(xcodebuild -version | head -n 1)
            log_success "Xcode가 설치되어 있습니다: $xcode_version"
        fi
    fi
}

# 프로젝트 디렉토리 생성
create_directories() {
    log_info "프로젝트 디렉토리 구조 생성 중..."
    
    local dirs=(
        "backend/app/models"
        "backend/app/routes" 
        "backend/app/services"
        "backend/app/utils"
        "backend/migrations"
        "iOSApp/Sources/App"
        "iOSApp/Sources/AR"
        "iOSApp/Sources/Models"
        "iOSApp/Sources/Persistence"
        "iOSApp/Sources/Services"
        "iOSApp/Sources/Views"
        "iOSApp/Resources/Assets.xcassets"
        "iOSApp/Resources/Models"
        "docs"
        "scripts"
    )
    
    for dir in "${dirs[@]}"; do
        mkdir -p "$dir"
    done
    
    log_success "디렉토리 구조가 생성되었습니다."
}

# Git 리포지토리 초기화
init_git() {
    log_info "Git 리포지토리 초기화 중..."
    
    if [ ! -d .git ]; then
        git init
        git add .
        git commit -m "Initial commit: AR Furniture project setup"
        log_success "Git 리포지토리가 초기화되었습니다."
    else
        log_info "Git 리포지토리가 이미 존재합니다."
    fi
}

# Docker 서비스 시작
start_docker_services() {
    log_info "Docker 서비스 시작 중..."
    
    cd backend
    docker-compose up -d
    
    log_info "서비스 상태 확인 중..."
    sleep 10
    
    if docker-compose ps | grep -q "Up"; then
        log_success "Docker 서비스가 성공적으로 시작되었습니다."
        log_info "API 서버: http://localhost:8000"
        log_info "데이터베이스: localhost:5432"
        log_info "Redis: localhost:6379"
    else
        log_error "Docker 서비스 시작에 실패했습니다."
        docker-compose logs
    fi
    
    cd ..
}

# 메인 실행 함수
main() {
    log_info "AR 가구 앱 개발 환경 설정을 시작합니다..."
    
    check_git
    check_docker
    check_xcode
    create_directories
    init_git
    start_docker_services
    
    log_success "🎉 개발 환경 설정이 완료되었습니다!"
    log_info "다음 단계:"
    echo "  1. Xcode에서 iOSApp/ARFurniture.xcodeproj 프로젝트 생성"
    echo "  2. iOS 시뮬레이터 또는 실제 기기에서 앱 실행"
    echo "  3. API 테스트: curl http://localhost:8000/health"
}

# 스크립트 실행
main "$@"