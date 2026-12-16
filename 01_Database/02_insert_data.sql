-- AI Chatbot Analytics Platform
-- 02_insert_data.sql - run second

USE AI_Chatbot_Analytics;

-- SAMPLE USERS
INSERT INTO users (username, email, country, signup_date)
VALUES
('Ali', 'ali@gmail.com', 'Pakistan', '2026-01-10'),
('Sara', 'sara@gmail.com', 'Pakistan', '2026-01-12'),
('Ahmed', 'ahmed@gmail.com', 'UAE', '2026-01-15'),
('Zoya', 'zoya@gmail.com', 'UK', '2026-01-18'),
('Usman', 'usman@gmail.com', 'Pakistan', '2026-01-20'),
('Ayesha', 'ayesha@gmail.com', 'USA', '2026-01-22'),
('Hamza', 'hamza@gmail.com', 'UAE', '2026-01-25'),
('Fatima', 'fatima@gmail.com', 'UK', '2026-01-28'),
('Bilal', 'bilal@gmail.com', 'Pakistan', '2026-02-01'),
('Hina', 'hina@gmail.com', 'USA', '2026-02-05');

-- SAMPLE CONVERSATIONS
INSERT INTO conversations
(user_id, conversation_date, conversation_title, status)
VALUES
(1, '2026-02-01 10:30:00', 'Python Basics', 'Completed'),
(1, '2026-02-02 11:00:00', 'SQL Learning', 'Completed'),
(2, '2026-02-02 12:15:00', 'Machine Learning', 'Active'),
(2, '2026-02-03 09:30:00', 'Data Analysis', 'Completed'),
(3, '2026-02-04 14:00:00', 'Python Errors', 'Completed'),
(4, '2026-02-05 15:30:00', 'AI Tools', 'Active'),
(5, '2026-02-06 16:00:00', 'SQL Queries', 'Completed'),
(6, '2026-02-07 10:00:00', 'Pandas Help', 'Completed'),
(7, '2026-02-08 13:30:00', 'Deep Learning', 'Active'),
(8, '2026-02-09 17:00:00', 'Python Projects', 'Completed'),
(9, '2026-02-10 11:30:00', 'Data Science', 'Completed'),
(10, '2026-02-11 12:00:00', 'SQL Joins', 'Active');

-- SAMPLE PROMPTS
INSERT INTO prompts
(conversation_id, prompt_text, category, prompt_date)
VALUES
(1, 'What is Python?', 'Python', '2026-02-01 10:35:00'),
(1, 'Explain Python variables', 'Python', '2026-02-01 10:40:00'),
(2, 'What is SQL?', 'SQL', '2026-02-02 11:05:00'),
(2, 'Explain SQL joins', 'SQL', '2026-02-02 11:10:00'),
(3, 'What is Machine Learning?', 'Machine Learning', '2026-02-02 12:20:00'),
(3, 'Explain supervised learning', 'Machine Learning', '2026-02-02 12:25:00'),
(4, 'What is Data Analysis?', 'Data Analysis', '2026-02-03 09:35:00'),
(4, 'Explain Pandas library', 'Python', '2026-02-03 09:40:00'),
(5, 'How to fix Python errors?', 'Python', '2026-02-04 14:05:00'),
(5, 'Explain Python functions', 'Python', '2026-02-04 14:10:00'),
(6, 'What are AI tools?', 'AI', '2026-02-05 15:35:00'),
(6, 'Explain ChatGPT', 'AI', '2026-02-05 15:40:00'),
(7, 'How to use GROUP BY?', 'SQL', '2026-02-06 16:05:00'),
(7, 'Explain SQL subqueries', 'SQL', '2026-02-06 16:10:00'),
(8, 'What is NumPy?', 'Python', '2026-02-07 10:05:00'),
(9, 'What is Deep Learning?', 'Deep Learning', '2026-02-08 13:35:00'),
(9, 'Explain neural networks', 'Deep Learning', '2026-02-08 13:40:00'),
(10, 'How to build Python projects?', 'Python', '2026-02-09 17:05:00'),
(11, 'What is Data Science?', 'Data Science', '2026-02-10 11:35:00'),
(12, 'Explain INNER JOIN', 'SQL', '2026-02-11 12:05:00');

-- SAMPLE MODEL USAGE
INSERT INTO model_usage
(prompt_id, model_name, input_tokens, output_tokens,
 response_time_seconds, estimated_cost)
VALUES
(1, 'GPT-4', 20, 100, 1.20, 0.002000),
(2, 'GPT-4', 30, 120, 1.50, 0.002500),
(3, 'GPT-3.5', 15, 80, 0.80, 0.001000),
(4, 'GPT-3.5', 25, 110, 1.00, 0.001500),
(5, 'GPT-4', 40, 150, 2.10, 0.003000),
(6, 'GPT-4', 35, 130, 1.80, 0.002800),
(7, 'GPT-3.5', 20, 90, 0.90, 0.001200),
(8, 'GPT-4', 25, 100, 1.40, 0.002000),
(9, 'GPT-4', 30, 140, 1.60, 0.002600),
(10, 'GPT-3.5', 18, 85, 0.85, 0.001100),
(11, 'GPT-4', 22, 95, 1.30, 0.002100),
(12, 'GPT-4', 28, 115, 1.55, 0.002400),
(13, 'GPT-3.5', 16, 75, 0.75, 0.001000),
(14, 'GPT-4', 32, 125, 1.70, 0.002700),
(15, 'GPT-3.5', 20, 90, 0.95, 0.001200),
(16, 'GPT-4', 45, 160, 2.20, 0.003500),
(17, 'GPT-4', 38, 145, 1.90, 0.003000),
(18, 'GPT-3.5', 24, 105, 1.10, 0.001400),
(19, 'GPT-4', 30, 130, 1.60, 0.002600),
(20, 'GPT-4', 26, 110, 1.45, 0.002300);

-- SAMPLE FEEDBACK
INSERT INTO feedback
(prompt_id, user_id, rating, comments, feedback_date)
VALUES
(1, 1, 5, 'Very helpful response', '2026-02-01'),
(2, 1, 4, 'Good explanation', '2026-02-01'),
(3, 1, 5, 'Excellent SQL explanation', '2026-02-02'),
(4, 1, 4, 'Helpful examples', '2026-02-02'),
(5, 2, 5, 'Great ML explanation', '2026-02-02'),
(6, 2, 3, 'Needs more examples', '2026-02-02'),
(7, 2, 4, 'Useful information', '2026-02-03'),
(8, 2, 5, 'Very clear answer', '2026-02-03'),
(9, 3, 4, 'Error solution worked', '2026-02-04'),
(10, 3, 5, 'Excellent Python help', '2026-02-04'),
(11, 4, 5, 'Very informative', '2026-02-05'),
(12, 4, 4, 'Good AI explanation', '2026-02-05'),
(13, 5, 3, 'Could be more detailed', '2026-02-06'),
(14, 5, 5, 'Perfect explanation', '2026-02-06'),
(15, 6, 4, 'Helpful answer', '2026-02-07'),
(16, 7, 5, 'Amazing explanation', '2026-02-08'),
(17, 7, 4, 'Good neural network example', '2026-02-08'),
(18, 8, 5, 'Very useful project ideas', '2026-02-09'),
(19, 9, 4, 'Nice explanation', '2026-02-10'),
(20, 10, 5, 'Excellent SQL JOIN example', '2026-02-11');

-- SAMPLE SUBSCRIPTIONS
INSERT INTO subscriptions
(user_id, plan_name, monthly_price, monthly_prompt_limit,
 premium_model_access, priority_support,
 start_date, end_date, status)
VALUES
(1, 'Premium', 25.00, 5000, TRUE, TRUE, '2026-02-01', '2026-02-28', 'Expired'),
(2, 'Basic', 10.00, 1000, FALSE, FALSE, '2026-02-01', '2026-02-28', 'Expired'),
(3, 'Free', 0.00, 100, FALSE, FALSE, '2026-02-05', NULL, 'Active'),
(4, 'Premium', 25.00, 5000, TRUE, TRUE, '2026-02-05', NULL, 'Active'),
(5, 'Basic', 10.00, 1000, FALSE, FALSE, '2026-02-06', NULL, 'Active'),
(6, 'Free', 0.00, 100, FALSE, FALSE, '2026-02-07', NULL, 'Active'),
(7, 'Premium', 25.00, 5000, TRUE, TRUE, '2026-02-08', NULL, 'Active'),
(8, 'Basic', 10.00, 1000, FALSE, FALSE, '2026-02-09', NULL, 'Active'),
(9, 'Free', 0.00, 100, FALSE, FALSE, '2026-02-10', NULL, 'Active'),
(10, 'Premium', 25.00, 5000, TRUE, TRUE, '2026-02-11', '2026-02-28', 'Cancelled');

-- VERIFICATION
SELECT * FROM users;
SELECT * FROM conversations;
SELECT * FROM prompts;
SELECT * FROM model_usage;
SELECT * FROM feedback;
SELECT * FROM subscriptions;
