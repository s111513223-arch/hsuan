-- SwapPhone 二手手機交易平台資料庫
-- 建議資料庫：MySQL 8.0+；字元集 utf8mb4
CREATE DATABASE IF NOT EXISTS swapphone
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE swapphone;

CREATE TABLE users (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nickname VARCHAR(60) NOT NULL,
  email VARCHAR(190) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE listings (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  seller_id BIGINT UNSIGNED NULL,
  brand VARCHAR(60) NOT NULL,
  model VARCHAR(160) NOT NULL,
  storage VARCHAR(40),
  color VARCHAR(60),
  condition_grade ENUM('近全新','九成新','八成新','七成新','其他') NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  description TEXT,
  status ENUM('draft','active','reserved','sold','removed') NOT NULL DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_listing_seller FOREIGN KEY (seller_id) REFERENCES users(id) ON DELETE SET NULL,
  INDEX idx_listing_search (brand, model),
  INDEX idx_listing_price (price),
  INDEX idx_listing_status_created (status, created_at)
) ENGINE=InnoDB;

CREATE TABLE listing_images (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  listing_id BIGINT UNSIGNED NOT NULL,
  image_url VARCHAR(2048) NOT NULL,
  sort_order SMALLINT UNSIGNED DEFAULT 0,
  FOREIGN KEY (listing_id) REFERENCES listings(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE favorites (
  user_id BIGINT UNSIGNED NOT NULL,
  listing_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, listing_id),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (listing_id) REFERENCES listings(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE conversations (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  listing_id BIGINT UNSIGNED NOT NULL,
  buyer_id BIGINT UNSIGNED NOT NULL,
  seller_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_listing_buyer (listing_id, buyer_id),
  FOREIGN KEY (listing_id) REFERENCES listings(id) ON DELETE CASCADE,
  FOREIGN KEY (buyer_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (seller_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE messages (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  conversation_id BIGINT UNSIGNED NOT NULL,
  sender_id BIGINT UNSIGNED NOT NULL,
  body TEXT NOT NULL,
  sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE CASCADE,
  FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_message_conversation_time (conversation_id, sent_at)
) ENGINE=InnoDB;

-- 範例商品資料（seller_id 留空，方便先匯入展示資料）
INSERT INTO listings (brand, model, storage, color, condition_grade, price, description) VALUES
('Apple','iPhone 15 Pro','256GB','原色鈦金屬','近全新',23900,'外觀保存良好，功能正常，附原盒與充電線。'),
('Samsung','Galaxy S24 Ultra','256GB','鈦灰','九成新',26800,'螢幕無刮傷，附保護殼與盒裝。'),
('Apple','iPhone 13','128GB','星光色','九成新',10900,'電池健康度良好，已恢復原廠設定。'),
('Google','Pixel 8','128GB','薄荷綠','八成新',12500,'正常使用痕跡，鏡頭與功能皆正常。');

-- 正式上線前：請使用安全的密碼雜湊、權限控管、輸入驗證與交易流程。
