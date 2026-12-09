-- 0.1
SELECT 'sports' AS table_name, COUNT(*) AS row_count FROM sports
UNION ALL SELECT 'facilities', COUNT(*) FROM facilities
UNION ALL SELECT 'coaches', COUNT(*) FROM coaches
UNION ALL SELECT 'athletes', COUNT(*) FROM athletes
UNION ALL SELECT 'teams', COUNT(*) FROM teams
UNION ALL SELECT 'team_members', COUNT(*) FROM team_members
UNION ALL SELECT 'memberships', COUNT(*) FROM memberships
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'medical_clearances', COUNT(*) FROM medical_clearances
UNION ALL SELECT 'training_sessions', COUNT(*) FROM training_sessions
UNION ALL SELECT 'attendance', COUNT(*) FROM attendance
UNION ALL SELECT 'competitions', COUNT(*) FROM competitions
UNION ALL SELECT 'competition_categories', COUNT(*) FROM competition_categories
UNION ALL SELECT 'results', COUNT(*) FROM results
UNION ALL SELECT 'awards', COUNT(*) FROM awards
ORDER BY row_count DESC;

-- 1.1
SELECT DISTINCT city
FROM athletes
ORDER BY city;

-- 1.2
SELECT athlete_id, first_name, last_name, birth_date, sport_rank
FROM athletes
WHERE sport_rank IN ('kms', 'ms', 'msmk')
  AND birth_date >= '2005-01-01'
ORDER BY birth_date DESC;

-- 1.3
SELECT session_id, team_id, session_date, start_time, duration_min, session_type
FROM training_sessions
WHERE status = 'completed'
  AND session_date BETWEEN '2026-11-01' AND '2026-11-30'
  AND duration_min >= 90
  AND session_type IN ('technical', 'tactical')
ORDER BY session_date, start_time
LIMIT 15;

-- 1.4
SELECT coach_id, first_name, last_name, category, hire_date, status
FROM coaches
WHERE NOT status = 'resigned'
  AND (category IN ('highest', 'national') OR hire_date < '2016-01-01')
ORDER BY hire_date;

-- 1.5
SELECT athlete_id, first_name, last_name, email
FROM athletes
WHERE email LIKE '%@gmail.com'
  AND city = 'Алматы'
ORDER BY last_name
LIMIT 10;

-- 1.6
SELECT athlete_id, first_name, last_name, birth_date, phone
FROM athletes
WHERE email IS NULL
ORDER BY birth_date DESC
LIMIT 10;

-- 1.7
SELECT competition_id, competition_name, level, city, start_date
FROM competitions
WHERE level IN ('national', 'international')
  AND start_date >= '2026-01-01'
ORDER BY start_date;

-- 1.8
SELECT payment_id, athlete_id, amount, payment_date, payment_method
FROM payments
WHERE status = 'completed'
  AND amount >= 100000
ORDER BY amount DESC
LIMIT 10;

-- 2.1
SELECT COUNT(*) AS active_athletes,
       COUNT(DISTINCT city) AS cities
FROM athletes
WHERE status = 'active';

-- 2.2
SELECT SUM(amount) AS income_2026
FROM payments
WHERE status = 'completed'
  AND payment_date >= '2026-01-01';

-- 2.3
SELECT ROUND(AVG(EXTRACT(YEAR FROM AGE(DATE '2026-12-07', birth_date))), 1) AS avg_age
FROM athletes
WHERE status <> 'inactive';

-- 2.4
SELECT MIN(price) AS cheapest_membership,
       MAX(price) AS most_expensive_membership
FROM memberships;

-- 2.5
SELECT COUNT(*) AS completed_sessions,
       ROUND(AVG(duration_min), 1) AS avg_duration_min,
       SUM(duration_min) / 60 AS total_hours
FROM training_sessions
WHERE status = 'completed';

-- 3.1
SELECT gender, status, COUNT(*) AS athletes_count
FROM athletes
GROUP BY gender, status
ORDER BY gender, athletes_count DESC;

-- 3.2
SELECT city, COUNT(*) AS athletes_count
FROM athletes
GROUP BY city
ORDER BY athletes_count DESC;

-- 3.3
SELECT payment_method, COUNT(*) AS payments_count, SUM(amount) AS total_amount
FROM payments
WHERE status = 'completed'
GROUP BY payment_method
ORDER BY total_amount DESC;

-- 3.4
SELECT status, COUNT(*) AS records
FROM attendance
GROUP BY status
ORDER BY records DESC;

-- 3.5
SELECT plan_type, COUNT(*) AS memberships_count, ROUND(AVG(price)) AS avg_price
FROM memberships
GROUP BY plan_type
ORDER BY avg_price;

-- 3.6
SELECT athlete_id, COUNT(*) AS starts, MIN(place) AS best_place, SUM(points) AS total_points
FROM results
WHERE place <= 8
GROUP BY athlete_id
HAVING SUM(points) >= 350
ORDER BY total_points DESC;

-- 3.7
SELECT athlete_id, COUNT(*) AS missed_sessions
FROM attendance
WHERE status = 'absent'
GROUP BY athlete_id
HAVING COUNT(*) >= 3
ORDER BY missed_sessions DESC, athlete_id;

-- 3.8
SELECT TO_CHAR(payment_date, 'YYYY-MM') AS month, COUNT(*) AS payments_count, SUM(amount) AS income
FROM payments
WHERE status = 'completed' AND payment_date >= '2026-01-01'
GROUP BY TO_CHAR(payment_date, 'YYYY-MM')
HAVING SUM(amount) > 2000000
ORDER BY month;

-- 3.9
SELECT facility_id, COUNT(*) AS sessions_count, SUM(duration_min) / 60 AS hours_used
FROM training_sessions
WHERE status = 'completed'
GROUP BY facility_id
HAVING COUNT(*) >= 20
ORDER BY sessions_count DESC;

-- 3.10
SELECT team_id, COUNT(*) AS sessions_count, ROUND(AVG(duration_min)) AS avg_duration
FROM training_sessions
WHERE status <> 'cancelled'
GROUP BY team_id
HAVING AVG(duration_min) >= 90
ORDER BY avg_duration DESC, team_id;

-- 4.1
SELECT t.team_name, t.age_group, c.first_name || ' ' || c.last_name AS coach, c.category
FROM teams t
INNER JOIN coaches c ON c.coach_id = t.coach_id
ORDER BY t.team_name;

-- 4.2
SELECT t.team_name, a.first_name, a.last_name, a.sport_rank, tm.role, tm.jersey_number
FROM team_members tm
INNER JOIN athletes a ON a.athlete_id = tm.athlete_id
INNER JOIN teams t ON t.team_id = tm.team_id
WHERE t.team_name = 'Футбол — ерлер'
  AND tm.left_date IS NULL
ORDER BY tm.jersey_number;

-- 4.3
SELECT a.first_name || ' ' || a.last_name AS athlete, s.sport_name, c.competition_name,
       c.level, cc.category_name, r.place
FROM results r
INNER JOIN athletes a ON a.athlete_id = r.athlete_id
INNER JOIN competition_categories cc ON cc.category_id = r.category_id
INNER JOIN competitions c ON c.competition_id = cc.competition_id
INNER JOIN sports s ON s.sport_id = c.sport_id
WHERE r.place = 1
  AND c.level <> 'city'
  AND s.sport_type = 'individual'
ORDER BY c.start_date DESC;

-- 4.4
SELECT a.athlete_id, a.first_name, a.last_name, a.registered_at, a.status
FROM athletes a
LEFT JOIN team_members tm ON tm.athlete_id = a.athlete_id
WHERE tm.athlete_id IS NULL
ORDER BY a.registered_at DESC;

-- 4.5
SELECT c.coach_id, c.first_name, c.last_name, c.hire_date, c.status
FROM coaches c
LEFT JOIN teams t ON t.coach_id = c.coach_id
WHERE t.team_id IS NULL
ORDER BY c.coach_id;

-- 4.6
SELECT f.facility_id, f.facility_name, f.facility_type, f.is_active
FROM facilities f
LEFT JOIN training_sessions s ON s.facility_id = f.facility_id
WHERE s.session_id IS NULL;

-- 4.7
SELECT t.team_id, t.team_name, COUNT(s.session_id) AS planned_sessions
FROM training_sessions s
RIGHT JOIN teams t ON t.team_id = s.team_id AND s.status = 'planned'
GROUP BY t.team_id, t.team_name
ORDER BY planned_sessions, t.team_id;

-- 4.8
SELECT *
FROM (
    SELECT c.coach_id, c.last_name AS coach, t.team_id, t.team_name
    FROM coaches c LEFT JOIN teams t ON t.coach_id = c.coach_id
    UNION
    SELECT c.coach_id, c.last_name AS coach, t.team_id, t.team_name
    FROM coaches c RIGHT JOIN teams t ON t.coach_id = c.coach_id
) AS full_join
WHERE coach_id IS NULL OR team_id IS NULL
ORDER BY coach_id;

-- 4.9
SELECT c.coach_id, c.last_name AS coach, t.team_id, t.team_name
FROM coaches c
FULL OUTER JOIN teams t ON t.coach_id = c.coach_id
WHERE c.coach_id IS NULL OR t.team_id IS NULL
ORDER BY c.coach_id;

-- 4.10
SELECT s.sport_name,
       COUNT(DISTINCT t.team_id) AS teams_count,
       COUNT(DISTINCT tm.athlete_id) AS athletes_count,
       COUNT(DISTINCT ts.session_id) AS completed_sessions
FROM sports s
INNER JOIN teams t ON t.sport_id = s.sport_id
INNER JOIN team_members tm ON tm.team_id = t.team_id AND tm.left_date IS NULL
INNER JOIN training_sessions ts ON ts.team_id = t.team_id AND ts.status = 'completed'
GROUP BY s.sport_name
ORDER BY athletes_count DESC;

-- 5.1
SELECT CASE
           WHEN AGE(DATE '2026-12-07', birth_date) < INTERVAL '12 years' THEN '1. Балалар (12 жасқа дейін)'
           WHEN AGE(DATE '2026-12-07', birth_date) < INTERVAL '16 years' THEN '2. Жасөспірімдер (12–15)'
           WHEN AGE(DATE '2026-12-07', birth_date) < INTERVAL '18 years' THEN '3. Жастар (16–17)'
           ELSE '4. Ересектер (18+)'
       END AS age_category,
       COUNT(*) AS athletes_count
FROM athletes
WHERE status <> 'inactive'
GROUP BY 1
ORDER BY 1;

-- 5.2
SELECT a.athlete_id, a.first_name, a.last_name, MAX(m.valid_until) AS valid_until,
       CASE
           WHEN MAX(m.valid_until) < DATE '2026-12-07' THEN 'Мерзімі өткен'
           WHEN MAX(m.valid_until) < DATE '2026-12-07' + 30 THEN '30 күнде бітеді'
           ELSE 'Жарамды'
       END AS clearance_status
FROM athletes a
INNER JOIN medical_clearances m ON m.athlete_id = a.athlete_id
WHERE a.status = 'active'
GROUP BY a.athlete_id, a.first_name, a.last_name
HAVING MAX(m.valid_until) < DATE '2026-12-07' + 30
ORDER BY valid_until;

-- 5.3
SELECT a.athlete_id, a.first_name, a.last_name,
       ROUND(100.0 * SUM(CASE WHEN at.status IN ('present', 'late') THEN 1 ELSE 0 END) / COUNT(*), 1) AS attendance_pct,
       CASE
           WHEN 100.0 * SUM(CASE WHEN at.status IN ('present', 'late') THEN 1 ELSE 0 END) / COUNT(*) >= 90 THEN 'Өте жақсы'
           WHEN 100.0 * SUM(CASE WHEN at.status IN ('present', 'late') THEN 1 ELSE 0 END) / COUNT(*) >= 75 THEN 'Жақсы'
           ELSE 'Төмен'
       END AS attendance_level
FROM athletes a
INNER JOIN attendance at ON at.athlete_id = a.athlete_id
WHERE a.status = 'active'
GROUP BY a.athlete_id, a.first_name, a.last_name
ORDER BY attendance_pct
LIMIT 15;

-- 5.4
SELECT coach_id, first_name, last_name, salary,
       CASE category
           WHEN 'second' THEN 'Екінші санат'
           WHEN 'first' THEN 'Бірінші санат'
           WHEN 'highest' THEN 'Жоғары санат'
           WHEN 'national' THEN 'Ұлттық құрама жаттықтырушысы'
       END AS category_kz
FROM coaches
WHERE status = 'active'
ORDER BY salary DESC;

-- 5.5
SELECT CASE award_type
           WHEN 'gold' THEN 'Алтын медаль'
           WHEN 'silver' THEN 'Күміс медаль'
           WHEN 'bronze' THEN 'Қола медаль'
           WHEN 'mvp' THEN 'Үздік ойыншы'
           WHEN 'best_of_year' THEN 'Жыл спортшысы'
           ELSE 'Әділ ойын'
       END AS award_kz,
       COUNT(*) AS awards_count
FROM awards
GROUP BY award_type
ORDER BY awards_count DESC;

-- 6.1
SELECT a.athlete_id, a.first_name || ' ' || a.last_name AS athlete, s.sport_name,
       SUM(r.points) AS rating_points,
       SUM(CASE WHEN w.award_type = 'gold' THEN 1 ELSE 0 END) AS gold,
       SUM(CASE WHEN w.award_type = 'silver' THEN 1 ELSE 0 END) AS silver,
       SUM(CASE WHEN w.award_type = 'bronze' THEN 1 ELSE 0 END) AS bronze
FROM results r
INNER JOIN athletes a ON a.athlete_id = r.athlete_id
INNER JOIN teams t ON t.team_id = r.team_id
INNER JOIN sports s ON s.sport_id = t.sport_id
LEFT JOIN awards w ON w.result_id = r.result_id
GROUP BY a.athlete_id, a.first_name, a.last_name, s.sport_name
ORDER BY rating_points DESC
LIMIT 15;

-- 6.2
SELECT t.team_name,
       COUNT(DISTINCT s.session_id) AS sessions,
       COUNT(*) AS records,
       ROUND(100.0 * SUM(CASE WHEN at.status IN ('present', 'late') THEN 1 ELSE 0 END) / COUNT(*), 1) AS attendance_pct
FROM teams t
INNER JOIN training_sessions s ON s.team_id = t.team_id AND s.status = 'completed'
INNER JOIN attendance at ON at.session_id = s.session_id
GROUP BY t.team_name
ORDER BY attendance_pct DESC;

-- 6.3
SELECT c.coach_id, c.first_name || ' ' || c.last_name AS coach, sp.sport_name,
       COUNT(DISTINCT t.team_id) AS teams,
       COUNT(DISTINCT CASE WHEN r.place = 1 THEN r.category_id END) AS gold,
       COUNT(DISTINCT CASE WHEN r.place = 2 THEN r.category_id END) AS silver,
       COUNT(DISTINCT CASE WHEN r.place = 3 THEN r.category_id END) AS bronze,
       ROUND(AVG(r.place), 1) AS avg_place
FROM coaches c
INNER JOIN sports sp ON sp.sport_id = c.sport_id
INNER JOIN teams t ON t.coach_id = c.coach_id
INNER JOIN results r ON r.team_id = t.team_id
GROUP BY c.coach_id, c.first_name, c.last_name, sp.sport_name
ORDER BY gold DESC, silver DESC, bronze DESC;

-- 6.4
SELECT c.coach_id, c.first_name || ' ' || c.last_name AS coach,
       COUNT(DISTINCT s.session_id) AS sessions_led,
       ROUND(100.0 * SUM(CASE WHEN at.status IN ('present', 'late') THEN 1 ELSE 0 END) / COUNT(*), 1) AS attendance_pct
FROM coaches c
INNER JOIN training_sessions s ON s.coach_id = c.coach_id AND s.status = 'completed'
INNER JOIN attendance at ON at.session_id = s.session_id
GROUP BY c.coach_id, c.first_name, c.last_name
ORDER BY attendance_pct DESC;

-- 6.5
SELECT s.sport_name,
       SUM(CASE WHEN w.award_type = 'gold' THEN 1 ELSE 0 END) AS gold,
       SUM(CASE WHEN w.award_type = 'silver' THEN 1 ELSE 0 END) AS silver,
       SUM(CASE WHEN w.award_type = 'bronze' THEN 1 ELSE 0 END) AS bronze,
       COUNT(*) AS medals_total
FROM awards w
INNER JOIN results r ON r.result_id = w.result_id
INNER JOIN teams t ON t.team_id = r.team_id
INNER JOIN sports s ON s.sport_id = t.sport_id
GROUP BY s.sport_name
ORDER BY gold DESC, silver DESC;

-- 6.6
SELECT a.athlete_id, a.first_name || ' ' || a.last_name AS athlete, t.team_name,
       MAX(m.valid_until) AS clearance_until
FROM athletes a
INNER JOIN team_members tm ON tm.athlete_id = a.athlete_id AND tm.left_date IS NULL
INNER JOIN teams t ON t.team_id = tm.team_id
LEFT JOIN medical_clearances m ON m.athlete_id = a.athlete_id
WHERE a.status = 'active'
GROUP BY a.athlete_id, a.first_name, a.last_name, t.team_name
HAVING MAX(m.valid_until) < DATE '2026-12-07' OR MAX(m.valid_until) IS NULL
ORDER BY clearance_until;
