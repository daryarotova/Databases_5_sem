-- 2.1. Операционное представление: карточка студента
CREATE OR REPLACE VIEW v_student_profile AS
SELECT
    s.student_id,
    s.surname,
    s.first_name,
    s.patronymic,
    s.email,
    s.status,
    sg.student_group_id,
    sg.name AS group_name,
    sp.specialty_id,
    sp.name AS specialty_name,
    f.faculty_id,
    f.name AS faculty_name
FROM student AS s
JOIN student_group sg ON sg.student_group_id = s.group_id
JOIN specialty sp ON sp.specialty_id = sg.specialty_id
JOIN faculty f ON f.faculty_id = sp.faculty_id;

BEGIN;

SELECT student_id, surname, status
FROM v_student_profile
WHERE student_id = 1;

UPDATE student
SET status = 'academic_leave'
WHERE student_id = 1;

SELECT student_id, surname, status
FROM v_student_profile
WHERE student_id = 1;

ROLLBACK;

-- 2.2. Аналитическое представление: рейтинг студентов
CREATE OR REPLACE VIEW v_student_group_rating AS
WITH student_stats AS (
    SELECT
        s.student_id,
        s.group_id,
        s.surname,
        s.first_name,
        COUNT(r.grade) AS grades_count,
        AVG(r.grade) AS avg_grade
    FROM student AS s
    LEFT JOIN grade_book gb ON gb.student_id = s.student_id
    LEFT JOIN grade_book_record r ON r.grade_book_id = gb.grade_book_id
    GROUP BY s.student_id, s.group_id, s.surname, s.first_name
)
SELECT
    sg.student_group_id,
    sg.name AS group_name,
    st.student_id,
    st.surname,
    st.first_name,
    st.grades_count,
    ROUND(st.avg_grade, 2) AS avg_grade,
    RANK() OVER (
        PARTITION BY st.group_id
        ORDER BY st.avg_grade DESC NULLS LAST
    ) AS place_in_group
FROM student_stats AS st
JOIN student_group sg ON sg.student_group_id = st.group_id;

-- используем в другом запросе: находим первые места среди студентов группы Э-21-1
SELECT
    group_name,
    student_id,
    surname,
    first_name,
    grades_count,
    avg_grade,
    place_in_group
FROM v_student_group_rating
WHERE group_name = 'Э-21-1' AND place_in_group = 1 AND grades_count > 0
ORDER BY surname, first_name, student_id;

-- 2.3. Представление для редактирования активных студентов
CREATE OR REPLACE VIEW v_active_students AS
SELECT
    student_id,
    surname,
    first_name,
    patronymic,
    email,
    phone,
    group_id,
    status,
    birth_date
FROM student
WHERE status = 'active'
WITH CHECK OPTION;

BEGIN;

-- студент остается активным
UPDATE v_active_students
SET phone = '89001230001'
WHERE student_id = 1
RETURNING student_id, surname, phone, status;

-- ожидается ошибка WITH CHECK OPTION, статус студента не изменится
-- проверить можео в терминале:
-- UPDATE v_active_students
-- SET status = 'graduated'
-- WHERE student_id = 1;

SELECT student_id, surname, phone, status
FROM v_active_students
WHERE student_id = 1;

ROLLBACK;