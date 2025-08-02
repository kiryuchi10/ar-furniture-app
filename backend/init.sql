-- AR 가구 앱 초기 데이터베이스 스키마

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    display_name VARCHAR(100),
    subscription_tier VARCHAR(20) DEFAULT 'free',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Furniture models catalog
CREATE TABLE IF NOT EXISTS furniture_models (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    category VARCHAR(100) NOT NULL,
    description TEXT,
    model_file_url VARCHAR(500) NOT NULL,
    thumbnail_url VARCHAR(500),
    is_premium BOOLEAN DEFAULT false,
    file_size_mb DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- User sessions (saved AR layouts)
CREATE TABLE IF NOT EXISTS ar_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    thumbnail_url VARCHAR(500),
    is_public BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Placed objects in sessions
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
    scale_x DECIMAL(10,6) DEFAULT 1,
    scale_y DECIMAL(10,6) DEFAULT 1,
    scale_z DECIMAL(10,6) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- User purchases for IAP
CREATE TABLE IF NOT EXISTS user_purchases (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    product_id VARCHAR(255) NOT NULL,
    transaction_id VARCHAR(255) UNIQUE NOT NULL,
    purchase_date TIMESTAMP NOT NULL,
    expiry_date TIMESTAMP,
    is_active BOOLEAN DEFAULT true
);

-- 샘플 가구 모델 데이터 삽입
INSERT INTO furniture_models (name, category, description, model_file_url, thumbnail_url, is_premium, file_size_mb) VALUES
('모던 소파', 'sofa', '심플하고 모던한 디자인의 3인용 소파', '/models/modern_sofa.usdz', '/thumbnails/modern_sofa.jpg', false, 2.5),
('원목 식탁', 'table', '천연 원목으로 제작된 4인용 식탁', '/models/wooden_table.usdz', '/thumbnails/wooden_table.jpg', false, 3.2),
('가죽 안락의자', 'chair', '프리미엄 가죽 소재의 안락의자', '/models/leather_chair.usdz', '/thumbnails/leather_chair.jpg', true, 1.8),
('북유럽 침대', 'bed', '북유럽 스타일의 킹사이즈 침대', '/models/nordic_bed.usdz', '/thumbnails/nordic_bed.jpg', true, 4.1),
('모듈러 책장', 'storage', '조립식 모듈러 책장 시스템', '/models/modular_shelf.usdz', '/thumbnails/modular_shelf.jpg', false, 2.8);

-- 인덱스 생성
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_furniture_models_category ON furniture_models(category);
CREATE INDEX IF NOT EXISTS idx_ar_sessions_user_id ON ar_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_placed_objects_session_id ON placed_objects(session_id);
CREATE INDEX IF NOT EXISTS idx_user_purchases_user_id ON user_purchases(user_id);