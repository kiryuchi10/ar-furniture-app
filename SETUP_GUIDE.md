# AR 가구 앱 설정 가이드

## 개발 환경 요구사항

### 필수 소프트웨어
- **Xcode 15+**: iOS 앱 개발
- **iOS 17+**: 타겟 버전
- **Docker Desktop**: 백엔드 서비스
- **Git**: 버전 관리

### 시스템 요구사항
- macOS (iOS 개발용)
- Windows/Linux (백엔드 개발 가능)
- 최소 8GB RAM
- 10GB 이상 여유 공간

## 설정 단계

### 1. 리포지토리 클론
```bash
git clone <repository-url>
cd ar-furniture-app
```

### 2. 백엔드 환경 설정
```bash
# Windows PowerShell
.\scripts\setup.ps1

# macOS/Linux
./scripts/setup.sh
```

### 3. Docker 서비스 확인
```bash
cd backend
docker-compose ps
```

### 4. API 테스트
```bash
curl http://localhost:8000/health
curl http://localhost:8000/api/v1/models
```

## 서비스 포트

- **API 서버**: http://localhost:8000
- **PostgreSQL**: localhost:5434
- **Redis**: localhost:6381

## iOS 프로젝트 생성 (다음 작업)

1. Xcode에서 새 프로젝트 생성
   - iOS App 템플릿 선택
   - SwiftUI 인터페이스 선택
   - iOS 17.0 최소 버전 설정

2. 프레임워크 추가
   - ARKit
   - RealityKit
   - Combine

3. Info.plist 설정
   - NSCameraUsageDescription 추가

## 문제 해결

### Docker 포트 충돌
포트가 이미 사용 중인 경우 `docker-compose.yml`에서 포트 번호를 변경하세요.

### Xcode 설치 확인
```bash
xcodebuild -version
```

### Docker 상태 확인
```bash
docker --version
docker info
```

## 다음 단계

Task 1.1 완료 후 다음 작업들을 진행합니다:
- Task 1.2: iOS 프로젝트 기본 구조 생성
- Task 1.3: 기본 ARKit "Hello AR" 앱 구현
- Task 1.4: Docker 백엔드 환경 구축 (완료)