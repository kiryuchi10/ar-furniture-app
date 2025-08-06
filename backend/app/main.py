from fastapi import FastAPI, HTTPException, Depends, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from fastapi.staticfiles import StaticFiles
from contextlib import asynccontextmanager
import os
import logging
from typing import List, Optional
import asyncpg
import redis.asyncio as redis
from datetime import datetime

# 로깅 설정
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# 전역 변수
db_pool = None
redis_client = None

@asynccontextmanager
async def lifespan(app: FastAPI):
    """애플리케이션 생명주기 관리"""
    # 시작 시 실행
    global db_pool, redis_client
    
    try:
        # PostgreSQL 연결 풀 생성
        database_url = os.getenv("DATABASE_URL", "postgresql://aruser:arpass123@localhost:5434/ar_furniture")
        db_pool = await asyncpg.create_pool(database_url, min_size=5, max_size=20)
        logger.info("PostgreSQL 연결 풀이 생성되었습니다.")
        
        # Redis 클라이언트 생성
        redis_url = os.getenv("REDIS_URL", "redis://:redis123@localhost:6381")
        redis_client = redis.from_url(redis_url, decode_responses=True)
        await redis_client.ping()
        logger.info("Redis 연결이 성공했습니다.")
        
    except Exception as e:
        logger.error(f"데이터베이스 연결 실패: {e}")
    
    yield
    
    # 종료 시 실행
    if db_pool:
        await db_pool.close()
        logger.info("PostgreSQL 연결 풀이 종료되었습니다.")
    
    if redis_client:
        await redis_client.close()
        logger.info("Redis 연결이 종료되었습니다.")

app = FastAPI(
    title="AR Furniture API",
    description="Backend API for AR Furniture Placement App",
    version="1.0.0",
    lifespan=lifespan
)

# CORS 설정
cors_origins = os.getenv("CORS_ORIGINS", "http://localhost:3000").split(",")
app.add_middleware(
    CORSMiddleware,
    allow_origins=cors_origins,
    allow_credentials=True,
    allow_methods=["GET", "POST", "PUT", "DELETE", "OPTIONS"],
    allow_headers=["*"],
)

# 정적 파일 서빙 설정
uploads_path = os.getenv("UPLOAD_PATH", "/app/uploads")
if os.path.exists(uploads_path):
    app.mount("/uploads", StaticFiles(directory=uploads_path), name="uploads")

# 의존성 함수들
async def get_db():
    """데이터베이스 연결 의존성"""
    if not db_pool:
        raise HTTPException(status_code=500, detail="Database connection not available")
    async with db_pool.acquire() as connection:
        yield connection

async def get_redis():
    """Redis 연결 의존성"""
    if not redis_client:
        raise HTTPException(status_code=500, detail="Redis connection not available")
    return redis_client

# 루트 엔드포인트
@app.get("/")
async def root():
    """루트 엔드포인트"""
    return {
        "message": "AR Furniture API Server",
        "version": "1.0.0",
        "timestamp": datetime.utcnow().isoformat(),
        "status": "running"
    }

# 헬스체크 엔드포인트
@app.get("/health")
async def health_check():
    """헬스체크 엔드포인트"""
    health_status = {
        "status": "healthy",
        "service": "ar-furniture-api",
        "timestamp": datetime.utcnow().isoformat(),
        "version": "1.0.0"
    }
    
    # 데이터베이스 연결 확인
    try:
        if db_pool:
            async with db_pool.acquire() as conn:
                await conn.fetchval("SELECT 1")
            health_status["database"] = "connected"
        else:
            health_status["database"] = "disconnected"
    except Exception as e:
        health_status["database"] = f"error: {str(e)}"
    
    # Redis 연결 확인
    try:
        if redis_client:
            await redis_client.ping()
            health_status["redis"] = "connected"
        else:
            health_status["redis"] = "disconnected"
    except Exception as e:
        health_status["redis"] = f"error: {str(e)}"
    
    return health_status

# 가구 모델 관련 엔드포인트
@app.get("/api/v1/models")
async def get_furniture_models(
    category: Optional[str] = None,
    is_premium: Optional[bool] = None,
    limit: int = 50,
    offset: int = 0,
    db=Depends(get_db)
):
    """가구 모델 목록 조회"""
    try:
        # 쿼리 구성
        query = """
            SELECT id, name, category, description, model_file_url, 
                   thumbnail_url, is_premium, price, file_size_mb, 
                   download_count, rating, tags, created_at
            FROM furniture_models 
            WHERE 1=1
        """
        params = []
        param_count = 0
        
        if category:
            param_count += 1
            query += f" AND category = ${param_count}"
            params.append(category)
        
        if is_premium is not None:
            param_count += 1
            query += f" AND is_premium = ${param_count}"
            params.append(is_premium)
        
        query += f" ORDER BY created_at DESC LIMIT ${param_count + 1} OFFSET ${param_count + 2}"
        params.extend([limit, offset])
        
        # 쿼리 실행
        rows = await db.fetch(query, *params)
        
        models = []
        for row in rows:
            models.append({
                "id": str(row["id"]),
                "name": row["name"],
                "category": row["category"],
                "description": row["description"],
                "model_url": row["model_file_url"],
                "thumbnail_url": row["thumbnail_url"],
                "is_premium": row["is_premium"],
                "price": float(row["price"]) if row["price"] else 0.0,
                "file_size_mb": float(row["file_size_mb"]) if row["file_size_mb"] else 0.0,
                "download_count": row["download_count"],
                "rating": float(row["rating"]) if row["rating"] else 0.0,
                "tags": row["tags"] or [],
                "created_at": row["created_at"].isoformat()
            })
        
        return {
            "success": True,
            "data": models,
            "total": len(models),
            "limit": limit,
            "offset": offset
        }
        
    except Exception as e:
        logger.error(f"가구 모델 조회 오류: {e}")
        raise HTTPException(status_code=500, detail="Internal server error")

@app.get("/api/v1/models/{model_id}")
async def get_furniture_model(model_id: str, db=Depends(get_db)):
    """특정 가구 모델 상세 조회"""
    try:
        query = """
            SELECT id, name, category, description, model_file_url, 
                   thumbnail_url, is_premium, price, file_size_mb, 
                   download_count, rating, tags, metadata, created_at
            FROM furniture_models 
            WHERE id = $1
        """
        
        row = await db.fetchrow(query, model_id)
        
        if not row:
            raise HTTPException(status_code=404, detail="Model not found")
        
        model = {
            "id": str(row["id"]),
            "name": row["name"],
            "category": row["category"],
            "description": row["description"],
            "model_url": row["model_file_url"],
            "thumbnail_url": row["thumbnail_url"],
            "is_premium": row["is_premium"],
            "price": float(row["price"]) if row["price"] else 0.0,
            "file_size_mb": float(row["file_size_mb"]) if row["file_size_mb"] else 0.0,
            "download_count": row["download_count"],
            "rating": float(row["rating"]) if row["rating"] else 0.0,
            "tags": row["tags"] or [],
            "metadata": row["metadata"] or {},
            "created_at": row["created_at"].isoformat()
        }
        
        return {"success": True, "data": model}
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"가구 모델 상세 조회 오류: {e}")
        raise HTTPException(status_code=500, detail="Internal server error")

@app.get("/api/v1/categories")
async def get_categories(db=Depends(get_db)):
    """가구 카테고리 목록 조회"""
    try:
        query = """
            SELECT category, COUNT(*) as count
            FROM furniture_models 
            GROUP BY category 
            ORDER BY count DESC
        """
        
        rows = await db.fetch(query)
        
        categories = []
        for row in rows:
            categories.append({
                "name": row["category"],
                "count": row["count"]
            })
        
        return {"success": True, "data": categories}
        
    except Exception as e:
        logger.error(f"카테고리 조회 오류: {e}")
        raise HTTPException(status_code=500, detail="Internal server error")

# 에러 핸들러
@app.exception_handler(404)
async def not_found_handler(request, exc):
    return JSONResponse(
        status_code=404,
        content={"success": False, "error": "Not found", "detail": str(exc.detail)}
    )

@app.exception_handler(500)
async def internal_error_handler(request, exc):
    return JSONResponse(
        status_code=500,
        content={"success": False, "error": "Internal server error"}
    )

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        app, 
        host="0.0.0.0", 
        port=8000,
        log_level="info",
        access_log=True
    )