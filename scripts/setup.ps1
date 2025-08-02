# AR 가구 앱 개발 환경 설정 스크립트 (Windows PowerShell)

# 색상 함수
function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Blue
}

function Write-Success {
    param([string]$Message)
    Write-Host "[SUCCESS] $Message" -ForegroundColor Green
}

function Write-Warning {
    param([string]$Message)
    Write-Host "[WARNING] $Message" -ForegroundColor Yellow
}

function Write-Error {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

# Docker 설치 확인
function Test-Docker {
    Write-Info "Docker 설치 상태 확인 중..."
    
    try {
        $dockerVersion = docker --version
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Docker가 설치되어 있습니다: $dockerVersion"
        }
    }
    catch {
        Write-Error "Docker가 설치되지 않았습니다."
        Write-Info "Docker Desktop을 설치해주세요: https://www.docker.com/products/docker-desktop"
        exit 1
    }
    
    try {
        docker info | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Docker가 정상적으로 실행 중입니다."
        }
    }
    catch {
        Write-Error "Docker가 실행되지 않고 있습니다."
        Write-Info "Docker Desktop을 시작해주세요."
        exit 1
    }
}

# Git 설정 확인
function Test-Git {
    Write-Info "Git 설정 확인 중..."
    
    try {
        $gitVersion = git --version
        if ($LASTEXITCODE -eq 0) {
            Write-Success "Git이 설치되어 있습니다: $gitVersion"
        }
    }
    catch {
        Write-Error "Git이 설치되지 않았습니다."
        Write-Info "Git을 설치해주세요: https://git-scm.com/download/win"
        exit 1
    }
}

# 프로젝트 디렉토리 생성
function New-ProjectDirectories {
    Write-Info "프로젝트 디렉토리 구조 생성 중..."
    
    $directories = @(
        "backend/app/models",
        "backend/app/routes", 
        "backend/app/services",
        "backend/app/utils",
        "backend/migrations",
        "iOSApp/Sources/App",
        "iOSApp/Sources/AR",
        "iOSApp/Sources/Models",
        "iOSApp/Sources/Persistence",
        "iOSApp/Sources/Services",
        "iOSApp/Sources/Views",
        "iOSApp/Resources/Assets.xcassets",
        "iOSApp/Resources/Models",
        "docs",
        "scripts"
    )
    
    foreach ($dir in $directories) {
        if (!(Test-Path $dir)) {
            New-Item -ItemType Directory -Path $dir -Force | Out-Null
        }
    }
    
    Write-Success "디렉토리 구조가 생성되었습니다."
}

# Git 리포지토리 초기화
function Initialize-Git {
    Write-Info "Git 리포지토리 초기화 중..."
    
    if (!(Test-Path ".git")) {
        git init
        git add .
        git commit -m "Initial commit: AR Furniture project setup"
        Write-Success "Git 리포지토리가 초기화되었습니다."
    }
    else {
        Write-Info "Git 리포지토리가 이미 존재합니다."
    }
}

# Docker 서비스 시작
function Start-DockerServices {
    Write-Info "Docker 서비스 시작 중..."
    
    Push-Location "backend"
    
    try {
        docker-compose up -d
        
        Write-Info "서비스 상태 확인 중..."
        Start-Sleep -Seconds 10
        
        $services = docker-compose ps
        if ($services -match "Up") {
            Write-Success "Docker 서비스가 성공적으로 시작되었습니다."
            Write-Info "API 서버: http://localhost:8000"
            Write-Info "데이터베이스: localhost:5432"
            Write-Info "Redis: localhost:6379"
        }
        else {
            Write-Error "Docker 서비스 시작에 실패했습니다."
            docker-compose logs
        }
    }
    finally {
        Pop-Location
    }
}

# 메인 실행 함수
function Main {
    Write-Info "AR 가구 앱 개발 환경 설정을 시작합니다..."
    
    Test-Git
    Test-Docker
    New-ProjectDirectories
    Initialize-Git
    Start-DockerServices
    
    Write-Success "🎉 개발 환경 설정이 완료되었습니다!"
    Write-Info "다음 단계:"
    Write-Host "  1. Xcode에서 iOSApp/ARFurniture.xcodeproj 프로젝트 생성 (macOS에서)"
    Write-Host "  2. iOS 시뮬레이터 또는 실제 기기에서 앱 실행"
    Write-Host "  3. API 테스트: curl http://localhost:8000/health"
}

# 스크립트 실행
Main