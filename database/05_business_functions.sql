-- 1
INSERT INTO athletes (first_name, last_name, gender, birth_date, phone, email, city, sport_rank, registered_at, status)
VALUES ('Әмір', 'Жақыпов', 'M', DATE '2011-05-14', '+7 707 111 19 19', NULL, 'Алматы', 'r2', DATE '2026-12-07', 'active');

INSERT INTO medical_clearances (athlete_id, exam_date, valid_until, doctor_name, result, notes)
SELECT athlete_id, DATE '2026-12-05', DATE '2027-12-05', 'Ким Д.В.', 'fit', 'Жаңа спортшы, тексеруден өтті'
FROM athletes WHERE phone = '+7 707 111 19 19';

INSERT INTO memberships (athlete_id, plan_type, start_date, end_date, price, status)
SELECT athlete_id, 'quarterly', DATE '2026-12-07', DATE '2027-03-07', 50400, 'active'
FROM athletes WHERE phone = '+7 707 111 19 19';

INSERT INTO payments (membership_id, athlete_id, amount, payment_date, payment_method, status)
SELECT m.membership_id, m.athlete_id, m.price, DATE '2026-12-07', 'kaspi', 'completed'
FROM memberships m JOIN athletes a ON a.athlete_id = m.athlete_id
WHERE a.phone = '+7 707 111 19 19';

INSERT INTO team_members (team_id, athlete_id, joined_date, role, jersey_number)
SELECT t.team_id, a.athlete_id, DATE '2026-12-07', 'player', 19
FROM teams t, athletes a
WHERE t.team_name = 'Футбол U16 ұлдар'
  AND a.phone = '+7 707 111 19 19'
  AND (SELECT COUNT(*) FROM team_members tm WHERE tm.team_id = t.team_id AND tm.left_date IS NULL) < t.max_members
  AND EXISTS (SELECT 1 FROM medical_clearances m
              WHERE m.athlete_id = a.athlete_id AND m.result = 'fit' AND m.valid_until >= DATE '2026-12-07');

SELECT t.team_name, a.first_name, a.last_name, tm.joined_date, tm.jersey_number,
       (SELECT COUNT(*) FROM team_members x WHERE x.team_id = t.team_id AND x.left_date IS NULL) AS team_size
FROM team_members tm
JOIN teams t ON t.team_id = tm.team_id
JOIN athletes a ON a.athlete_id = tm.athlete_id
WHERE a.phone = '+7 707 111 19 19';

-- 2
INSERT INTO training_sessions (team_id, coach_id, facility_id, session_date, start_time, duration_min, session_type, status)
SELECT t.team_id, t.coach_id, 10, d::date, TIME '17:00', 90,
       CASE EXTRACT(ISODOW FROM d) WHEN 1 THEN 'technical' WHEN 3 THEN 'tactical' ELSE 'physical' END,
       'planned'
FROM teams t
CROSS JOIN generate_series(DATE '2026-12-21', DATE '2026-12-27', INTERVAL '1 day') AS d
WHERE t.team_name = 'Футбол U16 ұлдар'
  AND EXTRACT(ISODOW FROM d) IN (1, 3, 5)
  AND NOT EXISTS (SELECT 1 FROM training_sessions s
                  WHERE s.facility_id = 10 AND s.session_date = d::date AND s.start_time = TIME '17:00');

SELECT s.session_date, TO_CHAR(s.session_date, 'Dy') AS day, s.start_time, s.duration_min,
       s.session_type, f.facility_name, c.last_name AS coach
FROM training_sessions s
JOIN teams t ON t.team_id = s.team_id
JOIN facilities f ON f.facility_id = s.facility_id
JOIN coaches c ON c.coach_id = s.coach_id
WHERE t.team_name = 'Футбол U16 ұлдар' AND s.session_date >= DATE '2026-12-07'
ORDER BY s.session_date;

-- 3
SELECT a.athlete_id, a.first_name, a.last_name, t.team_name,
       m.result, m.valid_until,
       CASE
           WHEN m.clearance_id IS NULL THEN 'Тексерілмеген — жарысқа жіберілмейді'
           WHEN m.valid_until < DATE '2026-12-12' THEN 'Мерзімі өткен — жарысқа жіберілмейді'
           WHEN m.result = 'unfit' THEN 'Жарамсыз — жарысқа жіберілмейді'
           WHEN m.result = 'limited' THEN 'Шектеулі рұқсат'
           ELSE 'Рұқсат бар'
       END AS decision
FROM athletes a
JOIN team_members tm ON tm.athlete_id = a.athlete_id AND tm.left_date IS NULL
JOIN teams t ON t.team_id = tm.team_id
LEFT JOIN medical_clearances m ON m.athlete_id = a.athlete_id
     AND m.valid_until = (SELECT MAX(x.valid_until) FROM medical_clearances x WHERE x.athlete_id = a.athlete_id)
WHERE t.team_name = 'Футбол U16 ұлдар'
ORDER BY decision, a.last_name;

SELECT CASE
           WHEN m.clearance_id IS NULL THEN 'Тексерілмеген'
           WHEN m.valid_until < DATE '2026-12-07' THEN 'Мерзімі өткен'
           WHEN m.result = 'unfit' THEN 'Жарамсыз'
           WHEN m.result = 'limited' THEN 'Шектеулі'
           ELSE 'Рұқсат бар'
       END AS clearance_status,
       COUNT(*) AS athletes
FROM athletes a
LEFT JOIN medical_clearances m ON m.athlete_id = a.athlete_id
     AND m.valid_until = (SELECT MAX(x.valid_until) FROM medical_clearances x WHERE x.athlete_id = a.athlete_id)
WHERE a.status <> 'inactive'
GROUP BY 1
ORDER BY athletes DESC;

-- 4
INSERT INTO competitions (sport_id, facility_id, competition_name, level, city, start_date, end_date)
SELECT sport_id, 1, 'Футбол: Алматы қаласының қысқы кубогы 2026', 'city', 'Алматы', DATE '2026-12-12', DATE '2026-12-13'
FROM sports WHERE sport_name = 'Футбол';

INSERT INTO competition_categories (competition_id, category_name, gender, age_group, participants_total)
SELECT competition_id, 'U16 ерлер', 'M', 'U16', 8
FROM competitions WHERE competition_name = 'Футбол: Алматы қаласының қысқы кубогы 2026';

INSERT INTO results (category_id, athlete_id, team_id, place, points)
SELECT cc.category_id, tm.athlete_id, tm.team_id, 2, 28.0
FROM competition_categories cc
JOIN competitions c ON c.competition_id = cc.competition_id
JOIN teams t ON t.team_name = 'Футбол U16 ұлдар'
JOIN team_members tm ON tm.team_id = t.team_id AND tm.left_date IS NULL
JOIN athletes a ON a.athlete_id = tm.athlete_id AND a.status = 'active'
WHERE c.competition_name = 'Футбол: Алматы қаласының қысқы кубогы 2026'
  AND EXISTS (SELECT 1 FROM medical_clearances m
              WHERE m.athlete_id = a.athlete_id
                AND m.result IN ('fit', 'limited')
                AND m.valid_until >= c.start_date);

INSERT INTO awards (athlete_id, result_id, award_type, award_date, description)
SELECT r.athlete_id, r.result_id,
       CASE r.place WHEN 1 THEN 'gold' WHEN 2 THEN 'silver' ELSE 'bronze' END,
       c.end_date, c.competition_name || ', ' || r.place || '-орын (команда)'
FROM results r
JOIN competition_categories cc ON cc.category_id = r.category_id
JOIN competitions c ON c.competition_id = cc.competition_id
WHERE c.competition_name = 'Футбол: Алматы қаласының қысқы кубогы 2026'
  AND r.place <= 3;

SELECT c.competition_name, cc.category_name, r.place, COUNT(*) AS athletes, MAX(w.award_type) AS award
FROM results r
JOIN competition_categories cc ON cc.category_id = r.category_id
JOIN competitions c ON c.competition_id = cc.competition_id
LEFT JOIN awards w ON w.result_id = r.result_id
WHERE c.competition_name = 'Футбол: Алматы қаласының қысқы кубогы 2026'
GROUP BY c.competition_name, cc.category_name, r.place;
