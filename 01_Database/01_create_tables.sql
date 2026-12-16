-- AI Chatbot Analytics Platform
-- 01_create_tables.sql - run first

DROP DATABASE IF EXISTS AI_Chatbot_Analytics;

CREATE DATABASE AI_Chatbot_Analytics;

USE AI_Chatbot_Analytics;

-- TABLE 1: users
CREATE TABLE users(
 user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    country VARCHAR(50),
    signup_date DATE
);
DESCRIBE users;

-- TABLE 2: conversations
CREATE TABLE conversations (
    conversation_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    conversation_date DATETIME,
    conversation_title VARCHAR(200),
    status VARCHAR(30),
    FOREIGN KEY (user_id)
    REFERENCES users(user_id)
);
DESCRIBE conversations;

-- TABLE 3: prompts
CREATE TABLE prompts (
    prompt_id INT PRIMARY KEY AUTO_INCREMENT,
    conversation_id INT NOT NULL,
    prompt_text TEXT NOT NULL,
    category VARCHAR(100),
    prompt_date DATETIME,
    FOREIGN KEY (conversation_id)
    REFERENCES conversations(conversation_id)
);
DESCRIBE prompts;

-- TABLE 4: model_usage
CREATE TABLE model_usage (
    usage_id INT PRIMARY KEY AUTO_INCREMENT,
    prompt_id INT NOT NULL,
    model_name VARCHAR(100) NOT NULL,
    input_tokens INT NOT NULL,
    output_tokens INT NOT NULL,
    response_time_seconds DECIMAL(8,2) NOT NULL,
    estimated_cost DECIMAL(10,6) NOT NULL,
    FOREIGN KEY (prompt_id)
    REFERENCES prompts(prompt_id),
    CHECK (input_tokens >= 0),
    CHECK (output_tokens >= 0),
    CHECK (response_time_seconds >= 0),
    CHECK (estimated_cost >= 0)
);
DESCRIBE model_usage;

-- TABLE 5: feedback
CREATE TABLE feedback (
    feedback_id INT PRIMARY KEY AUTO_INCREMENT,
    prompt_id INT NOT NULL,
    user_id INT NOT NULL,
    rating INT NOT NULL,
    comments VARCHAR(500),
    feedback_date DATE,
    FOREIGN KEY (prompt_id)
    REFERENCES prompts(prompt_id),
    FOREIGN KEY (user_id)
    REFERENCES users(user_id),
    CHECK (rating BETWEEN 1 AND 5)
);
DESCRIBE feedback;

-- TABLE 6: subscriptions
CREATE TABLE subscriptions (
    subscription_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    plan_name VARCHAR(50) NOT NULL,
    monthly_price DECIMAL(10,2) NOT NULL,
    monthly_prompt_limit INT NOT NULL,
    premium_model_access BOOLEAN DEFAULT FALSE,
    priority_support BOOLEAN DEFAULT FALSE,
    start_date DATE NOT NULL,
    end_date DATE,
    status VARCHAR(30) NOT NULL,
    FOREIGN KEY (user_id)
    REFERENCES users(user_id),
    CHECK (monthly_price >= 0),
    CHECK (monthly_prompt_limit >= 0),
    CHECK (status IN ('Active', 'Expired', 'Cancelled')),
    CHECK (end_date IS NULL OR end_date >= start_date)
);
DESCRIBE subscriptions;

-- INDEX
CREATE INDEX idx_prompt_category
ON prompts(category);

SHOW INDEX FROM prompts;
