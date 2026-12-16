-- AI Chatbot Analytics Platform
-- 04_analysis_queries.sql - run fourth

USE AI_Chatbot_Analytics;

-- DISTINCT countries
SELECT DISTINCT country
FROM users
ORDER BY country;

-- JOIN: users + conversations + prompts
SELECT
    u.username,
    c.conversation_title,
    p.prompt_text,
    p.category,
    p.prompt_date
FROM users u
INNER JOIN conversations c
ON u.user_id = c.user_id
INNER JOIN prompts p
ON c.conversation_id = p.conversation_id;

-- one user's conversations
SELECT
    u.username,
    c.conversation_title,
    c.conversation_date
FROM users u
INNER JOIN conversations c
ON u.user_id = c.user_id
WHERE u.username = 'Ali';

-- five-table join
SELECT
    u.username,
    c.conversation_title,
    p.prompt_text,
    p.category,
    m.model_name,
    m.input_tokens,
    m.output_tokens,
    m.response_time_seconds,
    m.estimated_cost,
    f.rating,
    f.comments
FROM users u
INNER JOIN conversations c
ON u.user_id = c.user_id
INNER JOIN prompts p
ON c.conversation_id = p.conversation_id
INNER JOIN model_usage m
ON p.prompt_id = m.prompt_id
INNER JOIN feedback f
ON p.prompt_id = f.prompt_id
AND f.user_id = u.user_id;

-- users with subscriptions
SELECT
    u.user_id,
    u.username,
    u.country,
    s.plan_name,
    s.monthly_price,
    s.monthly_prompt_limit,
    s.premium_model_access,
    s.priority_support,
    s.status
FROM users u
INNER JOIN subscriptions s
ON u.user_id = s.user_id
ORDER BY u.user_id;

-- latest subscription record per user
CREATE OR REPLACE VIEW user_latest_subscription AS
SELECT s.*
FROM subscriptions s
INNER JOIN (
    SELECT
        subscription_id,
        ROW_NUMBER() OVER (
            PARTITION BY user_id
            ORDER BY start_date DESC, subscription_id DESC
        ) AS recency_rank
    FROM subscriptions
) ranked
ON s.subscription_id = ranked.subscription_id
WHERE ranked.recency_rank = 1;

SELECT * FROM user_latest_subscription;

-- current active subscription per user
CREATE OR REPLACE VIEW user_active_subscription AS
SELECT *
FROM user_latest_subscription
WHERE status = 'Active';

SELECT * FROM user_active_subscription;

-- users per plan
SELECT
    plan_name,
    COUNT(DISTINCT user_id) AS historical_users,
    COUNT(*) AS total_subscription_records
FROM subscriptions
GROUP BY plan_name
ORDER BY total_subscription_records DESC;

-- active users per plan
SELECT
    plan_name,
    COUNT(*) AS active_subscriptions
FROM user_active_subscription
GROUP BY plan_name
ORDER BY active_subscriptions DESC;

-- subscription status breakdown
SELECT
    status,
    COUNT(*) AS total_subscriptions
FROM subscriptions
GROUP BY status
ORDER BY total_subscriptions DESC;

-- active revenue by plan
SELECT
    plan_name,
    COUNT(*) AS active_subscriptions,
    SUM(monthly_price) AS active_monthly_revenue
FROM user_active_subscription
GROUP BY plan_name
ORDER BY active_monthly_revenue DESC;

-- plan features
SELECT
    plan_name,
    premium_model_access,
    priority_support,
    COUNT(*) AS total_subscriptions
FROM subscriptions
GROUP BY
    plan_name,
    premium_model_access,
    priority_support
ORDER BY plan_name;

-- subscription expiry analysis
SELECT
    subscription_id,
    user_id,
    plan_name,
    start_date,
    end_date,
    status,
    CASE
        WHEN end_date IS NULL THEN 'No Expiry Date'
        WHEN end_date < start_date THEN 'Invalid Date'
        ELSE 'Expiry Date Set'
    END AS expiry_status
FROM subscriptions
ORDER BY user_id;

-- revenue by status
SELECT
    status,
    COUNT(*) AS total_subscriptions,
    SUM(monthly_price) AS total_revenue
FROM subscriptions
GROUP BY status
ORDER BY total_revenue DESC;

-- average price by plan
SELECT
    plan_name,
    ROUND(AVG(monthly_price), 2) AS average_monthly_price
FROM subscriptions
GROUP BY plan_name
ORDER BY average_monthly_price DESC;

-- premium subscribers
SELECT
    u.user_id,
    u.username,
    u.country,
    s.plan_name,
    s.monthly_price,
    s.status
FROM users u
INNER JOIN subscriptions s
ON u.user_id = s.user_id
WHERE s.plan_name = 'Premium';

-- users without subscriptions
SELECT
    u.user_id,
    u.username,
    u.email
FROM users u
WHERE NOT EXISTS (
    SELECT 1
    FROM subscriptions s
    WHERE s.user_id = u.user_id
);

-- subscription duration
SELECT
    subscription_id,
    user_id,
    plan_name,
    start_date,
    end_date,
    CASE
        WHEN end_date IS NULL THEN 'Ongoing'
        ELSE CONCAT(
            DATEDIFF(end_date, start_date),
            ' Days'
        )
    END AS subscription_duration
FROM subscriptions
ORDER BY user_id;

-- subscription summary
SELECT
    COUNT(*) AS total_subscription_records,
    COUNT(DISTINCT user_id) AS distinct_subscribed_users,
    SUM(CASE WHEN status = 'Active' THEN 1 ELSE 0 END) AS active_records,
    SUM(CASE WHEN status = 'Expired' THEN 1 ELSE 0 END) AS expired_records,
    SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_records,
    (SELECT COALESCE(SUM(monthly_price), 0)
     FROM user_active_subscription) AS active_monthly_revenue,
    ROUND(AVG(monthly_price), 2) AS average_subscription_price
FROM subscriptions;

-- basic statistics
SELECT
    (SELECT COUNT(*) FROM users) AS total_users,
    (SELECT COUNT(*) FROM conversations) AS total_conversations,
    (SELECT COUNT(*) FROM prompts) AS total_prompts;

-- popular prompt categories
SELECT
    category,
    COUNT(*) AS total_prompts
FROM prompts
GROUP BY category
ORDER BY total_prompts DESC;

-- model usage analysis
SELECT
    model_name,
    COUNT(*) AS total_requests,
    SUM(input_tokens) AS total_input_tokens,
    SUM(output_tokens) AS total_output_tokens,
    SUM(input_tokens + output_tokens) AS total_tokens
FROM model_usage
GROUP BY model_name
ORDER BY total_requests DESC;

-- average response time
SELECT
    model_name,
    ROUND(AVG(response_time_seconds), 2) AS average_response_time,
    MAX(response_time_seconds) AS maximum_response_time,
    MIN(response_time_seconds) AS minimum_response_time
FROM model_usage
GROUP BY model_name
ORDER BY average_response_time;

-- model cost analysis
SELECT
    model_name,
    SUM(estimated_cost) AS total_estimated_cost,
    ROUND(AVG(estimated_cost), 6) AS average_cost_per_request
FROM model_usage
GROUP BY model_name
ORDER BY total_estimated_cost DESC;

-- average rating
SELECT
    ROUND(AVG(rating), 2) AS average_rating,
    MAX(rating) AS highest_rating,
    MIN(rating) AS lowest_rating,
    COUNT(*) AS total_feedback
FROM feedback;

-- rating by category
SELECT
    p.category,
    ROUND(AVG(f.rating), 2) AS average_rating,
    COUNT(f.feedback_id) AS total_feedback
FROM prompts p
INNER JOIN feedback f
ON p.prompt_id = f.prompt_id
GROUP BY p.category
ORDER BY average_rating DESC;

-- most active users
SELECT
    u.username,
    COUNT(c.conversation_id) AS total_conversations
FROM users u
INNER JOIN conversations c
ON u.user_id = c.user_id
GROUP BY u.user_id, u.username
ORDER BY total_conversations DESC;

-- conversation status analysis
SELECT
    status,
    COUNT(*) AS total_conversations
FROM conversations
GROUP BY status
ORDER BY total_conversations DESC;

-- HAVING filter
SELECT
    category,
    COUNT(*) AS total_prompts
FROM prompts
GROUP BY category
HAVING COUNT(*) > 2
ORDER BY total_prompts DESC;

-- rating categories
SELECT
    feedback_id,
    rating,
    CASE
        WHEN rating = 5 THEN 'Excellent'
        WHEN rating = 4 THEN 'Good'
        WHEN rating = 3 THEN 'Average'
        ELSE 'Needs Improvement'
    END AS rating_category
FROM feedback;

-- daily prompts
SELECT
    DATE(prompt_date) AS prompt_day,
    COUNT(*) AS total_prompts
FROM prompts
GROUP BY DATE(prompt_date)
ORDER BY prompt_day;

-- subquery: above-average users
SELECT
    username
FROM users
WHERE user_id IN (
    SELECT user_id
    FROM conversations
    GROUP BY user_id
    HAVING COUNT(*) > (
        SELECT AVG(conversation_count)
        FROM (
            SELECT COUNT(*) AS conversation_count
            FROM conversations
            GROUP BY user_id
        ) AS user_counts
    )
);

-- CTE: conversations per user
WITH UserConversations AS (
    SELECT
        user_id,
        COUNT(*) AS total_conversations
    FROM conversations
    GROUP BY user_id
)
SELECT
    u.username,
    uc.total_conversations
FROM users u
INNER JOIN UserConversations uc
ON u.user_id = uc.user_id
ORDER BY uc.total_conversations DESC;

-- RANK
SELECT
    u.username,
    COUNT(c.conversation_id) AS total_conversations,
    RANK() OVER (
        ORDER BY COUNT(c.conversation_id) DESC
    ) AS user_rank
FROM users u
INNER JOIN conversations c
ON u.user_id = c.user_id
GROUP BY u.user_id, u.username;

-- DENSE_RANK
SELECT
    u.username,
    COUNT(c.conversation_id) AS total_conversations,
    DENSE_RANK() OVER (
        ORDER BY COUNT(c.conversation_id) DESC
    ) AS user_rank
FROM users u
INNER JOIN conversations c
ON u.user_id = c.user_id
GROUP BY u.user_id, u.username;

-- ROW_NUMBER
SELECT
    u.username,
    COUNT(c.conversation_id) AS total_conversations,
    ROW_NUMBER() OVER (
        ORDER BY COUNT(c.conversation_id) DESC
    ) AS row_num
FROM users u
INNER JOIN conversations c
ON u.user_id = c.user_id
GROUP BY u.user_id, u.username;

-- PARTITION BY
SELECT
    model_name,
    prompt_id,
    input_tokens,
    RANK() OVER (
        PARTITION BY model_name
        ORDER BY input_tokens DESC
    ) AS token_rank
FROM model_usage;

-- LAG
SELECT
    prompt_id,
    input_tokens,
    LAG(input_tokens) OVER (
        ORDER BY prompt_id
    ) AS previous_input_tokens
FROM model_usage;

-- LEAD
SELECT
    prompt_id,
    input_tokens,
    LEAD(input_tokens) OVER (
        ORDER BY prompt_id
    ) AS next_input_tokens
FROM model_usage;

-- VIEW: conversation summary
CREATE OR REPLACE VIEW user_conversation_summary AS
SELECT
    u.username,
    COUNT(c.conversation_id) AS total_conversations
FROM users u
INNER JOIN conversations c
ON u.user_id = c.user_id
GROUP BY u.user_id, u.username;

SELECT * FROM user_conversation_summary;

-- index verification
SHOW INDEX FROM prompts;

-- procedure: GetAllUsers
DROP PROCEDURE IF EXISTS GetAllUsers;

DELIMITER //

CREATE PROCEDURE GetAllUsers()
BEGIN
    SELECT * FROM users;
END //

DELIMITER ;

CALL GetAllUsers();

-- procedure: GetUserConversations
DROP PROCEDURE IF EXISTS GetUserConversations;

DELIMITER //

CREATE PROCEDURE GetUserConversations(
    IN input_user_id INT
)
BEGIN
    SELECT
        u.username,
        c.conversation_title,
        c.conversation_date
    FROM users u
    INNER JOIN conversations c
    ON u.user_id = c.user_id
    WHERE u.user_id = input_user_id;
END //

DELIMITER ;

CALL GetUserConversations(1);

-- transaction: ROLLBACK
START TRANSACTION;

UPDATE users
SET country = 'Pakistan'
WHERE user_id = 10;

SELECT * FROM users
WHERE user_id = 10;

ROLLBACK;

-- transaction: COMMIT (renewal)
START TRANSACTION;

INSERT INTO subscriptions
(user_id, plan_name, monthly_price, monthly_prompt_limit,
 premium_model_access, priority_support,
 start_date, end_date, status)
SELECT 1, 'Premium', 25.00, 5000, TRUE, TRUE, '2026-03-01', NULL, 'Active'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1
    FROM subscriptions
    WHERE user_id = 1
      AND start_date = '2026-03-01'
      AND status = 'Active'
);

SELECT * FROM subscriptions WHERE user_id = 1;

COMMIT;

-- NTILE
SELECT
    prompt_id,
    input_tokens,
    NTILE(4) OVER (
        ORDER BY input_tokens DESC
    ) AS token_group
FROM model_usage;

-- running total
SELECT
    prompt_id,
    input_tokens,
    SUM(input_tokens) OVER (
        ORDER BY prompt_id
    ) AS running_total
FROM model_usage;

-- UNION
SELECT country FROM users
UNION
SELECT country FROM users;

-- UNION ALL
SELECT country FROM users
UNION ALL
SELECT country FROM users;

-- EXISTS
SELECT
    u.user_id,
    u.username
FROM users u
WHERE EXISTS (
    SELECT 1
    FROM conversations c
    WHERE c.user_id = u.user_id
);

-- NOT EXISTS
SELECT
    u.user_id,
    u.username
FROM users u
WHERE NOT EXISTS (
    SELECT 1
    FROM conversations c
    WHERE c.user_id = u.user_id
);

-- model performance
SELECT
    m.model_name,
    COUNT(*) AS total_requests,
    ROUND(AVG(m.response_time_seconds), 2) AS avg_response_time,
    ROUND(AVG(f.rating), 2) AS avg_rating,
    ROUND(SUM(m.estimated_cost), 6) AS total_cost
FROM model_usage m
INNER JOIN feedback f
ON m.prompt_id = f.prompt_id
GROUP BY m.model_name
ORDER BY avg_rating DESC;

-- category performance
SELECT
    p.category,
    COUNT(p.prompt_id) AS total_prompts,
    SUM(m.input_tokens + m.output_tokens) AS total_tokens,
    ROUND(AVG(m.response_time_seconds), 2) AS avg_response_time,
    ROUND(AVG(f.rating), 2) AS avg_rating
FROM prompts p
INNER JOIN model_usage m
ON p.prompt_id = m.prompt_id
INNER JOIN feedback f
ON p.prompt_id = f.prompt_id
GROUP BY p.category
ORDER BY total_tokens DESC;

-- subscription + conversation usage
SELECT
    u.username,
    cs.plan_name,
    cs.monthly_prompt_limit,
    COUNT(c.conversation_id) AS total_conversations,
    cs.status
FROM user_active_subscription cs
INNER JOIN users u
ON cs.user_id = u.user_id
LEFT JOIN conversations c
ON u.user_id = c.user_id
GROUP BY
    u.user_id,
    u.username,
    cs.plan_name,
    cs.monthly_prompt_limit,
    cs.status
ORDER BY total_conversations DESC;

-- prompts per subscription
SELECT
    u.user_id,
    u.username,
    cs.plan_name,
    cs.monthly_prompt_limit,
    COUNT(p.prompt_id) AS total_prompts,
    cs.status
FROM user_active_subscription cs
INNER JOIN users u
    ON cs.user_id = u.user_id
LEFT JOIN conversations c
    ON u.user_id = c.user_id
LEFT JOIN prompts p
    ON c.conversation_id = p.conversation_id
GROUP BY
    u.user_id,
    u.username,
    cs.plan_name,
    cs.monthly_prompt_limit,
    cs.status
ORDER BY total_prompts DESC;

-- prompts per plan
SELECT
    cs.plan_name,
    COUNT(p.prompt_id) AS total_prompts,
    COUNT(DISTINCT cs.user_id) AS total_users,
    ROUND(
        COUNT(p.prompt_id) / COUNT(DISTINCT cs.user_id), 2
    ) AS average_prompts_per_user
FROM user_active_subscription cs
INNER JOIN users u
    ON cs.user_id = u.user_id
LEFT JOIN conversations c
    ON u.user_id = c.user_id
LEFT JOIN prompts p
    ON c.conversation_id = p.conversation_id
GROUP BY cs.plan_name
ORDER BY total_prompts DESC;

-- model usage by plan
SELECT
    cs.plan_name,
    m.model_name,
    COUNT(m.usage_id) AS total_requests,
    SUM(m.input_tokens + m.output_tokens) AS total_tokens,
    ROUND(AVG(m.response_time_seconds), 2) AS avg_response_time
FROM user_active_subscription cs
INNER JOIN users u
    ON cs.user_id = u.user_id
INNER JOIN conversations c
    ON u.user_id = c.user_id
INNER JOIN prompts p
    ON c.conversation_id = p.conversation_id
INNER JOIN model_usage m
    ON p.prompt_id = m.prompt_id
GROUP BY
    cs.plan_name,
    m.model_name
ORDER BY cs.plan_name, total_requests DESC;

-- satisfaction by plan
SELECT
    cs.plan_name,
    COUNT(f.feedback_id) AS total_feedback,
    ROUND(AVG(f.rating), 2) AS average_rating,
    SUM(CASE WHEN f.rating >= 4 THEN 1 ELSE 0 END)
        AS positive_feedback
FROM user_active_subscription cs
INNER JOIN users u
    ON cs.user_id = u.user_id
INNER JOIN conversations c
    ON u.user_id = c.user_id
INNER JOIN prompts p
    ON c.conversation_id = p.conversation_id
INNER JOIN feedback f
    ON p.prompt_id = f.prompt_id
GROUP BY cs.plan_name
ORDER BY average_rating DESC;

-- business performance by plan
WITH plan_revenue AS (
    SELECT
        plan_name,
        COUNT(*) AS active_subscriptions,
        SUM(monthly_price) AS active_monthly_revenue
    FROM user_active_subscription
    GROUP BY plan_name
),
plan_active_users AS (
    SELECT
        plan_name,
        COUNT(DISTINCT user_id) AS total_active_users
    FROM user_active_subscription
    GROUP BY plan_name
),
plan_usage AS (
    SELECT
        cs.plan_name,
        COUNT(DISTINCT c.conversation_id) AS total_conversations,
        COUNT(DISTINCT p.prompt_id) AS total_prompts
    FROM user_active_subscription cs
    LEFT JOIN conversations c
        ON cs.user_id = c.user_id
    LEFT JOIN prompts p
        ON c.conversation_id = p.conversation_id
    GROUP BY cs.plan_name
),
plan_ratings AS (
    SELECT
        cs.plan_name,
        COUNT(f.feedback_id) AS total_feedback,
        ROUND(AVG(f.rating), 2) AS average_rating
    FROM user_active_subscription cs
    INNER JOIN conversations c
        ON cs.user_id = c.user_id
    INNER JOIN prompts p
        ON c.conversation_id = p.conversation_id
    INNER JOIN feedback f
        ON p.prompt_id = f.prompt_id
    GROUP BY cs.plan_name
)
SELECT
    pau.plan_name,
    pau.total_active_users,
    COALESCE(rev.active_subscriptions, 0) AS active_subscriptions,
    COALESCE(rev.active_monthly_revenue, 0.00) AS active_monthly_revenue,
    COALESCE(usg.total_conversations, 0) AS total_conversations,
    COALESCE(usg.total_prompts, 0) AS total_prompts,
    COALESCE(rat.total_feedback, 0) AS total_feedback,
    rat.average_rating
FROM plan_active_users pau
LEFT JOIN plan_revenue rev
    ON pau.plan_name = rev.plan_name
LEFT JOIN plan_usage usg
    ON pau.plan_name = usg.plan_name
LEFT JOIN plan_ratings rat
    ON pau.plan_name = rat.plan_name
ORDER BY active_monthly_revenue DESC;

-- business summary, one row
SELECT
    (SELECT COUNT(*) FROM users)
        AS total_users,
    (SELECT COUNT(*) FROM conversations)
        AS total_conversations,
    (SELECT COUNT(*) FROM prompts)
        AS total_prompts,
    (SELECT COUNT(*) FROM feedback)
        AS total_feedback_records,
    (SELECT ROUND(AVG(rating), 2) FROM feedback)
        AS average_customer_rating,
    (SELECT COUNT(*) FROM user_active_subscription)
        AS current_active_subscriptions,
    (SELECT COALESCE(SUM(monthly_price), 0)
        FROM user_active_subscription)
        AS active_monthly_revenue,
    (SELECT plan_name
        FROM subscriptions
        GROUP BY plan_name
        ORDER BY COUNT(*) DESC
        LIMIT 1)
        AS most_popular_plan_by_records,
    (SELECT model_name
        FROM model_usage
        GROUP BY model_name
        ORDER BY COUNT(*) DESC
        LIMIT 1)
        AS most_used_model;

-- VIEW: subscription analysis
CREATE OR REPLACE VIEW subscription_analysis AS
SELECT
    u.user_id,
    u.username,
    u.country,
    s.subscription_id,
    s.plan_name,
    s.monthly_price,
    s.monthly_prompt_limit,
    s.premium_model_access,
    s.priority_support,
    s.start_date,
    s.end_date,
    s.status
FROM users u
INNER JOIN subscriptions s
    ON u.user_id = s.user_id;

SELECT * FROM subscription_analysis;

-- SHOW TABLES
SHOW TABLES;

-- table counts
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

-- SHOW FULL TABLES
SHOW FULL TABLES;

SHOW INDEX FROM subscriptions;

SHOW CREATE TABLE subscriptions;

-- six-table join
SELECT
    u.username,
    s.plan_name,
    s.monthly_price,
    c.conversation_title,
    p.prompt_text,
    p.category,
    m.model_name,
    m.input_tokens,
    m.output_tokens,
    m.response_time_seconds,
    m.estimated_cost,
    f.rating,
    f.comments
FROM users u
INNER JOIN user_latest_subscription s
    ON u.user_id = s.user_id
INNER JOIN conversations c
    ON u.user_id = c.user_id
INNER JOIN prompts p
    ON c.conversation_id = p.conversation_id
INNER JOIN model_usage m
    ON p.prompt_id = m.prompt_id
INNER JOIN feedback f
    ON p.prompt_id = f.prompt_id
    AND f.user_id = u.user_id
ORDER BY u.user_id;
