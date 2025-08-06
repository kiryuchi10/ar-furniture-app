# AR Furniture iOS App

SwiftUI + ARKit 기반 가구 배치 앱

## 프로젝트 구조

```
iOSApp/
├── Sources/
│   ├── App/
│   │   ├── ARFurnitureApp.swift
│   │   └── ContentView.swift
│   ├── AR/
│   │   ├── ARViewController.swift
│   │   ├── ARViewContainer.swift
│   │   └── ARCoordinator.swift
│   ├── Models/
│   │   ├── FurnitureModel.swift
│   │   ├── ARSession.swift
│   │   └── PlacedObject.swift
│   ├── Persistence/
│   │   ├── PersistenceController.swift
│   │   └── CoreDataStack.swift
│   ├── Services/
│   │   ├── APIService.swift
│   │   ├── ModelLoader.swift
│   │   └── CacheManager.swift
│   └── Views/
│       ├── ARView/
│       ├── Catalog/
│       ├── Settings/
│       └── Common/
└── Resources/
    ├── Assets.xcassets/
    ├── Models/
    │   └── *.usdz
    └── Info.plist
```

## 개발 환경

- Xcode 15+
- iOS 17+
- Swift 5.9+
- SwiftUI
- ARKit + RealityKit

## 다음 단계

1. Xcode에서 새 프로젝트 생성
2. ARKit 및 RealityKit 프레임워크 추가
3. Info.plist에 카메라 권한 설정
4. 기본 AR 뷰 구현