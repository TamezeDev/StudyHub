-- Comprobación de datos
SELECT
    COUNT(*) AS total_matriculas,
    COUNT(nota_final) AS evaluadas,
    COUNT(*) FILTER (
        WHERE
            estado = 'Aprobado'
    ) AS aprobadas,
    COUNT(*) FILTER (
        WHERE
            estado = 'Suspenso'
    ) AS suspensas,
    COUNT(*) FILTER (
        WHERE
            estado = 'Activa'
    ) AS activas,
    ROUND(AVG(nota_final), 2) AS nota_media,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE
                estado = 'Aprobado'
        ) / NULLIF(COUNT(nota_final), 0),
        1
    ) AS pct_aprobados_evaluadas
FROM
    public.matriculas;