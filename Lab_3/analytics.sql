-- 1.1. Рейтинг студентов по среднему баллу внутри учебных групп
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
JOIN student_group sg ON sg.student_group_id = st.group_id
ORDER BY sg.name, place_in_group, st.surname, st.first_name, st.student_id;

-- 1.2. Интервалы между последовательными экзаменами студентов
WITH exams AS (
    SELECT
        s.student_id,
        s.surname,
        s.first_name,
        r.grade_book_record_id,
        c.name AS course_name,
        r.grade,
        r.exam_date
    FROM student AS s
    JOIN grade_book gb ON gb.student_id = s.student_id
    JOIN grade_book_record r ON r.grade_book_id = gb.grade_book_id
    JOIN course_offering co ON co.course_offering_id = r.course_offering_id
    JOIN course c ON c.course_id = co.course_id
    WHERE r.grade IS NOT NULL AND r.exam_date IS NOT NULL
),
exam_sequence AS (
    SELECT
        exams.*,
        LAG(grade_book_record_id) OVER (
            PARTITION BY student_id
            ORDER BY exam_date, grade_book_record_id
        ) AS previous_record_id,
        LAG(exam_date) OVER (
            PARTITION BY student_id
            ORDER BY exam_date, grade_book_record_id
        ) AS previous_exam_date
    FROM exams
)
SELECT
    surname,
    first_name,
    grade_book_record_id AS gb_id,
    course_name,
    grade,
    exam_date,
    previous_record_id,
    previous_exam_date,
    exam_date - previous_exam_date AS days_since_previous_exam
FROM exam_sequence
ORDER BY surname, first_name, student_id, exam_date, grade_book_record_id;

-- 1.3. Вклад каждого назначения дисциплины в нагрузку преподавателя
WITH offerings_workload AS (
    SELECT
        t.teacher_id,
        t.surname AS teacher_surname,
        t.first_name AS teacher_name,
        co.course_offering_id AS course,
        co.year_start,
        co.year_end,
        co.semester,
        sg.name AS group_name,
        c.code AS course_code,
        c.name AS course_name,
        c.credits,
        SUM(c.credits) OVER (
            PARTITION BY t.teacher_id
        ) AS teacher_total_credits
    FROM course_offering AS co
    JOIN teacher t ON t.teacher_id = co.teacher_id
    JOIN course c ON c.course_id = co.course_id
    JOIN student_group sg ON sg.student_group_id = co.group_id
)
SELECT
    teacher_id,
    teacher_surname,
    teacher_name,
    course,
    year_start,
    year_end,
    semester,
    group_name,
    course_code,
    course_name,
    credits,
    teacher_total_credits AS total_credits,
    ROUND(100.0 * credits / teacher_total_credits, 2) AS share_percent
FROM offerings_workload
ORDER BY teacher_surname, teacher_name, teacher_id, year_start, semester, course;
