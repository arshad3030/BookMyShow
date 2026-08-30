-- ============================================================================
-- P2: List all shows on a given date, at a given theatre, with show timings.
-- Target: MySQL 8.0+. Run after 01_schema.sql and 02_sample_data.sql.
--
-- Parameters (edit these two lines to query a different theatre/date):
-- ============================================================================

SET @theatre_name = 'PVR: Nexus';
SET @show_date     = '2026-04-25';

SELECT
    m.title                AS movie_title,
    m.certificate,
    l.language_name        AS language,
    f.format_name           AS `format`,
    a.audio_type_name       AS audio,
    sc.screen_name          AS screen,
    s.show_date,
    s.show_time
FROM shows s
JOIN screens     sc ON sc.screen_id = s.screen_id
JOIN theatres    t  ON t.theatre_id = sc.theatre_id
JOIN movies      m  ON m.movie_id = s.movie_id
JOIN languages   l  ON l.language_id = s.language_id
JOIN formats     f  ON f.format_id = s.format_id
JOIN audio_types a  ON a.audio_type_id = s.audio_type_id
WHERE t.theatre_name = @theatre_name
  AND s.show_date = @show_date
ORDER BY m.title, s.show_time;
