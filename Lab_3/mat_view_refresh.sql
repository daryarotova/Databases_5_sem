-- 4. Управление актуальностью данных

-- в период сессии обновлять представление вручную 
-- раз в сутки после внесения оценок за день,
-- допустимая задержка актуализации — до 24 часов,
-- такой срок подходит для ежедневной сводки деканата.

REFRESH MATERIALIZED VIEW mv_course_semester_performance;

BEGIN;

SELECT course_code,
    year_start,
    year_end,
    semester,
    grades_count,
    avg_grade,
    twos_count,
    fives_count
FROM mv_course_semester_performance
WHERE course_code = 'BD-101' AND year_start = 2024 AND semester = 1;

-- меняем пятерку на двойку
UPDATE grade_book_record
SET grade = 2
WHERE grade_book_record_id = 13
RETURNING grade_book_record_id, grade;

-- данные устаревшие
SELECT course_code,
    year_start,
    year_end,
    semester,
    grades_count,
    avg_grade,
    twos_count,
    fives_count
FROM mv_course_semester_performance
WHERE course_code = 'BD-101' AND year_start = 2024 AND semester = 1;

-- обновляем
REFRESH MATERIALIZED VIEW mv_course_semester_performance;

-- в отчете - новая оценка
SELECT course_code,
    year_start,
    year_end,
    semester,
    grades_count,
    avg_grade,
    twos_count,
    fives_count
FROM mv_course_semester_performance
WHERE course_code = 'BD-101' AND year_start = 2024 AND semester = 1;

ROLLBACK;