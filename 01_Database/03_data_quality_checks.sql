-- AI Chatbot Analytics Platform
-- 03_data_quality_checks.sql - run third
-- A, B: 0 rows expected. C: rows expected.

USE AI_Chatbot_Analytics;

-- SECTION A: ERROR CHECKS (0 rows expected)

-- duplicate subscriptions
SELECT
    user_id,
    plan_name,
    start_date,
    COUNT(*) AS duplicate_count
FROM subscriptions
GROUP BY user_id, plan_name, start_date
HAVING COUNT(*) > 1;

-- empty plan names
SELECT *
FROM subscriptions
WHERE plan_name = '';

-- invalid plans
SELECT *
FROM subscriptions
WHERE plan_name NOT IN ('Free', 'Basic', 'Premium');

-- prompt dated before its conversation
SELECT
    p.prompt_id,
    c.conversation_id,
    c.conversation_date,
    p.prompt_date
FROM prompts p
INNER JOIN conversations c
ON p.conversation_id = c.conversation_id
WHERE p.prompt_date < c.conversation_date;

-- feedback owner mismatch
SELECT
    f.feedback_id,
    f.user_id AS feedback_user_id,
    c.user_id AS prompt_owner_user_id
FROM feedback f
INNER JOIN prompts p
ON f.prompt_id = p.prompt_id
INNER JOIN conversations c
ON p.conversation_id = c.conversation_id
WHERE f.user_id <> c.user_id;

-- SECTION B: SCHEMA CHECKS (0 rows expected)

-- duplicate primary keys, all tables
SELECT 'users' AS table_name, user_id AS pk_value, COUNT(*) AS total
FROM users
GROUP BY user_id
HAVING COUNT(*) > 1

UNION ALL

SELECT 'conversations', conversation_id, COUNT(*)
FROM conversations
GROUP BY conversation_id
HAVING COUNT(*) > 1

UNION ALL

SELECT 'prompts', prompt_id, COUNT(*)
FROM prompts
GROUP BY prompt_id
HAVING COUNT(*) > 1

UNION ALL

SELECT 'model_usage', usage_id, COUNT(*)
FROM model_usage
GROUP BY usage_id
HAVING COUNT(*) > 1

UNION ALL

SELECT 'feedback', feedback_id, COUNT(*)
FROM feedback
GROUP BY feedback_id
HAVING COUNT(*) > 1

UNION ALL

SELECT 'subscriptions', subscription_id, COUNT(*)
FROM subscriptions
GROUP BY subscription_id
HAVING COUNT(*) > 1;

-- orphan subscriptions
SELECT s.*
FROM subscriptions s
LEFT JOIN users u
ON s.user_id = u.user_id
WHERE u.user_id IS NULL;

-- orphan conversations
SELECT c.*
FROM conversations c
LEFT JOIN users u
ON c.user_id = u.user_id
WHERE u.user_id IS NULL;

-- orphan prompts
SELECT p.*
FROM prompts p
LEFT JOIN conversations c
ON p.conversation_id = c.conversation_id
WHERE c.conversation_id IS NULL;

-- orphan model usage
SELECT m.*
FROM model_usage m
LEFT JOIN prompts p
ON m.prompt_id = p.prompt_id
WHERE p.prompt_id IS NULL;

-- orphan feedback (prompt)
SELECT f.*
FROM feedback f
LEFT JOIN prompts p
ON f.prompt_id = p.prompt_id
WHERE p.prompt_id IS NULL;

-- orphan feedback (user)
SELECT f.*
FROM feedback f
LEFT JOIN users u
ON f.user_id = u.user_id
WHERE u.user_id IS NULL;

-- schema re-checks

-- invalid or empty statuses
SELECT *
FROM subscriptions
WHERE status IS NULL OR status = ''
   OR status NOT IN ('Active', 'Expired', 'Cancelled');

-- negative prices
SELECT *
FROM subscriptions
WHERE monthly_price < 0;

-- negative prompt limits
SELECT *
FROM subscriptions
WHERE monthly_prompt_limit < 0;

-- invalid date ranges
SELECT *
FROM subscriptions
WHERE end_date IS NOT NULL
AND end_date < start_date;

-- ratings outside 1-5 or missing
SELECT *
FROM feedback
WHERE rating IS NULL
   OR rating NOT BETWEEN 1 AND 5;

-- negative or missing tokens
SELECT *
FROM model_usage
WHERE input_tokens < 0
   OR output_tokens < 0
   OR input_tokens IS NULL
   OR output_tokens IS NULL;

-- negative response time or cost
SELECT *
FROM model_usage
WHERE response_time_seconds < 0
   OR estimated_cost < 0;

-- null checks, users
SELECT * FROM users
WHERE username IS NULL OR email IS NULL;

-- null checks, conversations
SELECT * FROM conversations
WHERE user_id IS NULL;

-- null checks, prompts
SELECT * FROM prompts
WHERE conversation_id IS NULL
   OR prompt_text IS NULL;

-- null checks, model usage
SELECT * FROM model_usage
WHERE prompt_id IS NULL
   OR model_name IS NULL
   OR input_tokens IS NULL
   OR output_tokens IS NULL
   OR response_time_seconds IS NULL
   OR estimated_cost IS NULL;

-- null checks, feedback
SELECT * FROM feedback
WHERE prompt_id IS NULL
   OR user_id IS NULL
   OR rating IS NULL;

-- null checks, subscriptions
SELECT * FROM subscriptions
WHERE user_id IS NULL
   OR plan_name IS NULL
   OR monthly_price IS NULL
   OR monthly_prompt_limit IS NULL
   OR status IS NULL;

-- SECTION C: SUMMARY CHECKS (rows expected)

-- subscription history
SELECT
    user_id,
    COUNT(*) AS total_subscription_records,
    GROUP_CONCAT(plan_name ORDER BY start_date) AS plan_timeline
FROM subscriptions
GROUP BY user_id
HAVING COUNT(*) > 1
ORDER BY user_id;

-- missing values, users
SELECT
    COUNT(*) AS total_users,
    SUM(username IS NULL) AS missing_usernames,
    SUM(email IS NULL) AS missing_emails
FROM users;

-- missing values, prompts
SELECT
    COUNT(*) AS total_prompts,
    SUM(category IS NULL) AS missing_categories
FROM prompts;

-- row counts, all tables
SELECT 'users' AS table_name, COUNT(*) AS total_records
FROM users

UNION ALL

SELECT 'conversations', COUNT(*) FROM conversations

UNION ALL

SELECT 'prompts', COUNT(*) FROM prompts

UNION ALL

SELECT 'model_usage', COUNT(*) FROM model_usage

UNION ALL

SELECT 'feedback', COUNT(*) FROM feedback

UNION ALL

SELECT 'subscriptions', COUNT(*) FROM subscriptions;
