from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

app = FastAPI(
    title="AR Furniture API",
    description="Backend API for AR Furniture Placement App",
    version="1.0.0"
)

# CORS 설정
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # 개발 환경에서는 모든 origin 허용
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
async def root():
    """루트 엔드포인트"""
    return {"message": "AR Furniture API Server", "version": "1.0.0"}

@app.get("/health")
async def health_check():
    """헬스체크 엔드포인트"""
    return {"status": "healthy", "service": "ar-furniture-api"}

@app.get("/api/v1/models")
async def get_furniture_models():
    """가구 모델 목록 조회"""
    # 임시 데이터 - 추후 데이터베이스 연동
    models = [
        {
            "id": "1",
            "name": "모던 소파",
            "category": "sofa",
            "description": "심플하고 모던한 디자인의 3인용 소파",
            "thumbnail_url": "/thumbnails/modern_sofa.jpg",
            "is_premium": False
        },
        {
            "id": "2", 
            "name": "원목 식탁",
            "category": "table",
            "description": "천연 원목으로 제작된 4인용 식탁",
            "thumbnail_url": "/thumbnails/wooden_table.jpg",
            "is_premium": False
        },
        {
            "id": "3",
            "name": "가죽 안락의자", 
            "category": "chair",
            "description": "프리미엄 가죽 소재의 안락의자",
            "thumbnail_url": "/thumbnails/leather_chair.jpg",
            "is_premium": True
        }
    ]
    
    return {"success": True, "data": models}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)