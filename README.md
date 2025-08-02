# AR 가구 배치 앱

iOS ARKit을 활용한 가구 배치 및 시각화 애플리케이션

## 프로젝트 구조

```
ARFurniture/
├── .github/
│   └── workflows/
│       └── ci.yml
├── backend/
│   ├── docker-compose.yml
│   ├── Dockerfile
│   ├── requirements.txt
│   ├── app/
│   │   ├── main.py
│   │   ├── models/
│   │   ├── routes/
│   │   └── services/
│   └── migrations/
├── iOSApp/
│   ├── ARFurniture.xcodeproj
│   ├── Sources/
│   │   ├── App/
│   │   ├── AR/
│   │   ├── Models/
│   │   ├── Persistence/
│   │   ├── Services/
│   │   └── Views/
│   └── Resources/
│       ├── Assets.xcassets
│       └── Models/
│           └── *.usdz
├── docs/
│   ├── Roadmap.md
│   └── ERD.drawio
└── scripts/
    ├── setup.sh
    └── deploy.sh
```

## 기술 스택

### iOS 앱
- **UI Framework**: SwiftUI + UIKit (ARKit 연동)
- **AR Framework**: ARKit + RealityKit
- **상태 관리**: Combine
- **로컬 저장소**: Core Data
- **네트워킹**: URLSession + async/await
- **결제**: StoreKit 2

### 백엔드
- **API 서버**: FastAPI (Python)
- **데이터베이스**: PostgreSQL
- **캐시**: Redis
- **컨테이너화**: Docker + Docker Compose

### DevOps
- **CI/CD**: GitHub Actions
- **배포**: Docker Compose
- **모니터링**: 로그 집계

## 개발 환경 설정

### 필수 요구사항
- Xcode 15+
- iOS 17+ 타겟
- Docker Desktop
- Git

### 설치 및 실행

1. **리포지토리 클론**
```bash
git clone <repository-url>
cd ar-furniture-app
```

2. **백엔드 환경 설정**
```bash
cd backend
docker-compose up -d
```

3. **iOS 앱 실행**
- Xcode에서 `iOSApp/ARFurniture.xcodeproj` 열기
- iOS 시뮬레이터 또는 실제 기기에서 실행

## 8주 개발 로드맵

- **1주차**: 환경 세팅 & 기본 ARKit 예제
- **2주차**: 평면 감지 & USDZ 로딩
- **3주차**: SwiftUI 레이아웃 & Combine
- **4주차**: Core Data & 백엔드 연동
- **5주차**: 모델 최적화 & 캐싱
- **6주차**: StoreKit IAP 연동
- **7주차**: 공유 기능 구현
- **8주차**: 통합 테스트 & 배포

## 라이선스

MIT License