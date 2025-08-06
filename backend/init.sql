-- AR 가구 앱 초기 데이터베이스 스키마
-- PostgreSQL 15+ 호환

-- UUID 확장 활성화
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users table - 사용자 정보
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    display_name VARCHAR(100),
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    subscription_tier VARCHAR(20) DEFAULT 'free',
    is_active BOOLEAN DEFAULT true,
    premium_expires_at TIMESTAMP,
    last_login_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Furniture models catalog - 가구 모델 카탈로그
CREATE TABLE IF NOT EXISTS furniture_models (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    category VARCHAR(100) NOT NULL,
    description TEXT,
    model_file_url VARCHAR(500) NOT NULL,
    thumbnail_url VARCHAR(500),
    is_premium BOOLEAN DEFAULT false,
    price DECIMAL(10,2) DEFAULT 0.00,
    file_size_mb DECIMAL(10,2),
    download_count INTEGER DEFAULT 0,
    rating DECIMAL(3,2) DEFAULT 0.00,
    tags TEXT[],
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- User sessions (saved AR layouts) - AR 세션 저장
CREATE TABLE IF NOT EXISTS ar_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    thumbnail_url VARCHAR(500),
    is_public BOOLEAN DEFAULT false,
    share_token VARCHAR(100) UNIQUE,
    view_count INTEGER DEFAULT 0,
    like_count INTEGER DEFAULT 0,
    session_data JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Placed objects in sessions - 세션 내 배치된 객체들
CREATE TABLE IF NOT EXISTS placed_objects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id UUID REFERENCES ar_sessions(id) ON DELETE CASCADE,
    model_id UUID REFERENCES furniture_models(id),
    position_x DECIMAL(10,6) NOT NULL,
    position_y DECIMAL(10,6) NOT NULL,
    position_z DECIMAL(10,6) NOT NULL,
    rotation_x DECIMAL(10,6) DEFAULT 0,
    rotation_y DECIMAL(10,6) DEFAULT 0,
    rotation_z DECIMAL(10,6) DEFAULT 0,
    rotation_w DECIMAL(10,6) DEFAULT 1,
    scale_x DECIMAL(10,6) DEFAULT 1,
    scale_y DECIMAL(10,6) DEFAULT 1,
    scale_z DECIMAL(10,6) DEFAULT 1,
    custom_properties JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- User purchases for IAP - 인앱 구매 내역
CREATE TABLE IF NOT EXISTS user_purchases (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    product_id VARCHAR(255) NOT NULL,
    transaction_id VARCHAR(255) UNIQUE NOT NULL,
    receipt_data TEXT,
    purchase_date TIMESTAMP NOT NULL,
    expiry_date TIMESTAMP,
    is_active BOOLEAN DEFAULT true,
    platform VARCHAR(20) DEFAULT 'ios',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Shared sessions - 공유된 세션 관리
CREATE TABLE IF NOT EXISTS shared_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id UUID REFERENCES ar_sessions(id) ON DELETE CASCADE,
    shared_by UUID REFERENCES users(id) ON DELETE CASCADE,
    share_token VARCHAR(100) UNIQUE NOT NULL,
    expires_at TIMESTAMP,
    view_count INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- User favorites - 사용자 즐겨찾기
CREATE TABLE IF NOT EXISTS user_favorites (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    model_id UUID REFERENCES furniture_models(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, model_id)
);

-- 샘플 가구 모델 데이터 삽입
INSERT INTO furniture_models (name, category, description, model_file_url, thumbnail_url, is_premium, price, file_size_mb, tags) VALUES
('모던 소파', 'sofa', '심플하고 모던한 디자인의 3인용 소파', '/models/modern_sofa.usdz', '/thumbnails/modern_sofa.jpg', false, 0.00, 2.5, ARRAY['모던', '소파', '거실']),
('원목 식탁', 'table', '천연 원목으로 제작된 4인용 식탁', '/models/wooden_table.usdz', '/thumbnails/wooden_table.jpg', false, 0.00, 3.2, ARRAY['원목', '식탁', '다이닝']),
('가죽 안락의자', 'chair', '프리미엄 가죽 소재의 안락의자', '/models/leather_chair.usdz', '/thumbnails/leather_chair.jpg', true, 4.99, 1.8, ARRAY['프리미엄', '가죽', '의자']),
('북유럽 침대', 'bed', '북유럽 스타일의 킹사이즈 침대', '/models/nordic_bed.usdz', '/thumbnails/nordic_bed.jpg', true, 7.99, 4.1, ARRAY['프리미엄', '북유럽', '침대']),
('모듈러 책장', 'storage', '조립식 모듈러 책장 시스템', '/models/modular_shelf.usdz', '/thumbnails/modular_shelf.jpg', false, 0.00, 2.8, ARRAY['수납', '책장', '모듈러']),
('유리 커피테이블', 'table', '강화유리와 메탈 프레임의 커피테이블', '/models/glass_coffee_table.usdz', '/thumbnails/glass_coffee_table.jpg', false, 0.00, 1.9, ARRAY['유리', '커피테이블', '모던']),
('빈티지 옷장', 'storage', '클래식한 빈티지 스타일 옷장', '/models/vintage_wardrobe.usdz', '/thumbnails/vintage_wardrobe.jpg', true, 9.99, 5.2, ARRAY['프리미엄', '빈티지', '옷장']),
('스탠딩 데스크', 'desk', '높이 조절 가능한 스탠딩 데스크', '/models/standing_desk.usdz', '/thumbnails/standing_desk.jpg', true, 12.99, 3.7, ARRAY['프리미엄', '데스크', '오피스']);

-- 테스트 사용자 생성
INSERT INTO users (email, password_hash, display_name, first_name, last_name) VALUES
('test@example.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj/VJWZrxnlO', 'Test User', 'Test', 'User');

-- 인덱스 생성 (성능 최적화)
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_active ON users(is_active);
CREATE INDEX IF NOT EXISTS idx_furniture_models_category ON furniture_models(category);
CREATE INDEX IF NOT EXISTS idx_furniture_models_premium ON furniture_models(is_premium);
CREATE INDEX IF NOT EXISTS idx_furniture_models_tags ON furniture_models USING GIN(tags);
CREATE INDEX IF NOT EXISTS idx_ar_sessions_user_id ON ar_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_ar_sessions_public ON ar_sessions(is_public);
CREATE INDEX IF NOT EXISTS idx_ar_sessions_share_token ON ar_sessions(share_token);
CREATE INDEX IF NOT EXISTS idx_placed_objects_session_id ON placed_objects(session_id);
CREATE INDEX IF NOT EXISTS idx_placed_objects_model_id ON placed_objects(model_id);
CREATE INDEX IF NOT EXISTS idx_user_purchases_user_id ON user_purchases(user_id);
CREATE INDEX IF NOT EXISTS idx_user_purchases_active ON user_purchases(is_active);
CREATE INDEX IF NOT EXISTS idx_shared_sessions_token ON shared_sessions(share_token);
CREATE INDEX IF NOT EXISTS idx_user_favorites_user_id ON user_favorites(user_id);

-- updated_at 트리거 함수 생성
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- updated_at 트리거 생성
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_furniture_models_updated_at BEFORE UPDATE ON furniture_models FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_ar_sessions_updated_at BEFORE UPDATE ON ar_sessions FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- 공유 토큰 생성 함수
CREATE OR REPLACE FUNCTION generate_share_token()
RETURNS TEXT AS $$
BEGIN
    RETURN encode(gen_random_bytes(16), 'hex');
END;
$$ language 'plpgsql';

-- 권한 부여
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO aruser;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO aruser;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO aruser;