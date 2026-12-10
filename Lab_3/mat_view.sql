-- 3. Успеваемость по дисциплинам и семестрам

CREATE MATERIALIZED VIEW mv_course_semester_performance AS
SELECT
    c.course_id,
    c.code AS course_code,
    c.name AS course_name,
    co.year_start,
    co.year_end,
    co.semester,
    COUNT(*) AS grades_count,
    ROUND(AVG(r.grade), 2) AS avg_grade,
    SUM(CASE WHEN r.grade = 2 THEN 1 ELSE 0 END) AS twos_count,
    SUM(CASE WHEN r.grade = 5 THEN 1 ELSE 0 END) AS fives_count
FROM course AS c
JOIN course_offering co ON co.course_id = c.course_id
JOIN grade_book_record r ON r.course_offering_id = co.course_offering_id
WHERE r.grade IS NOT NULL
GROUP BY c.course_id, c.code, c.name, co.year_start, co.year_end, co.semester;

SELECT
    course_code,
    course_name,
    year_start,
    year_end,
    semester,
    grades_count,
    avg_grade,
    twos_count,
    fives_count
FROM mv_course_semester_performance
ORDER BY year_start, semester, course_name, course_code;
