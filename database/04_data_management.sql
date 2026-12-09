-- UPDATE 1
SELECT coach_id, first_name, last_name, salary FROM coaches
WHERE coach_id IN (SELECT t.coach_id FROM teams t
                   JOIN results r ON r.team_id = t.team_id
                   WHERE r.place = 1
                   GROUP BY t.coach_id HAVING COUNT(DISTINCT r.category_id) >= 2)
ORDER BY coach_id;

UPDATE coaches
SET salary = ROUND(salary * 1.10, -3)
WHERE coach_id IN (SELECT t.coach_id FROM teams t
                   JOIN results r ON r.team_id = t.team_id
                   WHERE r.place = 1
                   GROUP BY t.coach_id HAVING COUNT(DISTINCT r.category_id) >= 2);

SELECT coach_id, first_name, last_name, salary FROM coaches
WHERE coach_id IN (SELECT t.coach_id FROM teams t
                   JOIN results r ON r.team_id = t.team_id
                   WHERE r.place = 1
                   GROUP BY t.coach_id HAVING COUNT(DISTINCT r.category_id) >= 2)
ORDER BY coach_id;

-- UPDATE 2
SELECT COUNT(*) AS to_cancel FROM training_sessions
WHERE facility_id = 2 AND status = 'planned'
  AND session_date BETWEEN '2026-12-14' AND '2026-12-20';

UPDATE training_sessions
SET status = 'cancelled'
WHERE facility_id = 2 AND status = 'planned'
  AND session_date BETWEEN '2026-12-14' AND '2026-12-20';

SELECT status, COUNT(*) FROM training_sessions GROUP BY status ORDER BY status;

-- DELETE
SELECT COUNT(*) AS to_delete FROM training_sessions
WHERE status = 'cancelled' AND session_date < '2026-12-07';

DELETE FROM training_sessions
WHERE status = 'cancelled' AND session_date < '2026-12-07';

SELECT status, COUNT(*) FROM training_sessions GROUP BY status ORDER BY status;

-- ALTER TABLE 1
ALTER TABLE athletes ADD COLUMN total_points NUMERIC(7,1) NOT NULL DEFAULT 0;

UPDATE athletes a
SET total_points = (SELECT COALESCE(SUM(r.points), 0) FROM results r WHERE r.athlete_id = a.athlete_id);

SELECT athlete_id, first_name, last_name, total_points FROM athletes
ORDER BY total_points DESC LIMIT 5;

-- ALTER TABLE 2
ALTER TABLE memberships
    ADD CONSTRAINT chk_memberships_price_min CHECK (price >= 10000);

-- DROP TABLE
CREATE TABLE memberships_archive AS
SELECT * FROM memberships WHERE status IN ('expired', 'cancelled') AND end_date < '2026-01-01';

SELECT COUNT(*) AS archived_rows FROM memberships_archive;

DROP TABLE memberships_archive;
