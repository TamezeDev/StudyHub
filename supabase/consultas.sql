-- StudyHub - Consultas varias
-- Listado resumido de matrículas
SELECT
    m.matricula_id,
    e.nombre || ' ' || e.primer_apellido AS estudiante,
    c.nombre AS curso,
    m.fecha_matricula,
    m.nota_final,
    m.estado
FROM
    public.matriculas m
    JOIN public.estudiantes e ON e.estudiante_id = m.estudiante_id
    JOIN public.cursos c ON c.curso_id = m.curso_id
ORDER BY
    m.fecha_matricula DESC;

-- Detalle completo de una matrícula
SELECT
    m.matricula_id,
    CONCAT_WS (
        ' ',
        e.nombre,
        e.primer_apellido,
        e.segundo_apellido
    ) AS nombre_completo,
    e.email,
    c.nombre AS curso,
    c.horas,
    c.plazas,
    m.fecha_matricula,
    m.nota_final,
    m.estado
FROM
    public.matriculas m
    JOIN public.estudiantes e ON e.estudiante_id = m.estudiante_id
    JOIN public.cursos c ON c.curso_id = m.curso_id
WHERE
    m.matricula_id = 1;

-- Búsqueda por nombre/apellido y filtros por curso y estado
SELECT
    m.matricula_id,
    e.nombre || ' ' || e.primer_apellido AS estudiante,
    c.nombre AS curso,
    m.nota_final,
    m.estado
FROM
    public.matriculas m
    JOIN public.estudiantes e ON e.estudiante_id = m.estudiante_id
    JOIN public.cursos c ON c.curso_id = m.curso_id
WHERE
    (
        e.nombre ILIKE '%ana%'
        OR e.primer_apellido ILIKE '%ana%'
    )
    AND c.nombre = 'Dart y Supabase'
    AND m.estado = 'Aprobado';

-- Ordenación por nota final
SELECT
    m.matricula_id,
    e.nombre || ' ' || e.primer_apellido AS estudiante,
    c.nombre AS curso,
    m.nota_final,
    m.estado
FROM
    public.matriculas m
    JOIN public.estudiantes e ON e.estudiante_id = m.estudiante_id
    JOIN public.cursos c ON c.curso_id = m.curso_id
ORDER BY
    m.nota_final DESC NULLS LAST,
    m.fecha_matricula ASC;

-- Estadísticas globales
SELECT
    COUNT(*) AS total_matriculas,
    COUNT(m.nota_final) AS evaluadas,
    COUNT(*) FILTER (
        WHERE
            m.estado = 'Aprobado'
    ) AS aprobadas,
    COUNT(*) FILTER (
        WHERE
            m.estado = 'Suspenso'
    ) AS suspensas,
    COUNT(*) FILTER (
        WHERE
            m.estado = 'Activa'
    ) AS activas,
    ROUND(AVG(m.nota_final), 2) AS nota_media,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE
                m.estado = 'Aprobado'
        ) / NULLIF(COUNT(m.nota_final), 0),
        1
    ) AS pct_aprobados_evaluadas
FROM
    public.matriculas m;

-- 6. Estadísticas por curso
SELECT
    c.nombre AS curso,
    COUNT(m.matricula_id) AS total_matriculas,
    COUNT(m.nota_final) AS evaluadas,
    ROUND(AVG(m.nota_final), 2) AS nota_media,
    COUNT(*) FILTER (
        WHERE
            m.estado = 'Aprobado'
    ) AS aprobadas
FROM
    public.cursos c
    LEFT JOIN public.matriculas m ON m.curso_id = c.curso_id
GROUP BY
    c.curso_id,
    c.nombre
ORDER BY
    total_matriculas DESC,
    c.nombre ASC;