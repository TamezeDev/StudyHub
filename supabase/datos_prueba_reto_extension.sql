-- Datos de prueba extensión reto
INSERT INTO
    public.evaluaciones (matricula_id, concepto, nota, peso_porcentaje)
SELECT
    m.matricula_id,
    v.concepto,
    v.nota,
    v.peso_porcentaje
FROM
    (
        VALUES
            -- Ana López - Dart y Supabase: 7*0.3 + 9*0.3 + 8*0.4 = 8.00 (Aprobado)
            (
                'Ana',
                'López',
                'Dart y Supabase',
                'Práctica 1',
                7.00,
                30
            ),
            (
                'Ana',
                'López',
                'Dart y Supabase',
                'Práctica 2',
                9.00,
                30
            ),
            (
                'Ana',
                'López',
                'Dart y Supabase',
                'Examen final',
                8.00,
                40
            ),
            -- Ana López - SQL Avanzado: 6*0.3 + 7*0.3 + 7*0.4 = 6.70 (Aprobado)
            (
                'Ana',
                'López',
                'SQL Avanzado',
                'Práctica 1',
                6.00,
                30
            ),
            (
                'Ana',
                'López',
                'SQL Avanzado',
                'Práctica 2',
                7.00,
                30
            ),
            (
                'Ana',
                'López',
                'SQL Avanzado',
                'Examen final',
                7.00,
                40
            ),
            -- Carlos Pérez - Java Backend: 7*0.3 + 8*0.3 + 7*0.4 = 7.30 (Aprobado)
            (
                'Carlos',
                'Pérez',
                'Java Backend',
                'Práctica 1',
                7.00,
                30
            ),
            (
                'Carlos',
                'Pérez',
                'Java Backend',
                'Práctica 2',
                8.00,
                30
            ),
            (
                'Carlos',
                'Pérez',
                'Java Backend',
                'Examen final',
                7.00,
                40
            ),
            -- Carlos Pérez - Desarrollo con Flutter: 6*0.3 + 8*0.3 + 7*0.4 = 7.00 (Aprobado)
            (
                'Carlos',
                'Pérez',
                'Desarrollo con Flutter',
                'Práctica 1',
                6.00,
                30
            ),
            (
                'Carlos',
                'Pérez',
                'Desarrollo con Flutter',
                'Práctica 2',
                8.00,
                30
            ),
            (
                'Carlos',
                'Pérez',
                'Desarrollo con Flutter',
                'Examen final',
                7.00,
                40
            ),
            -- Juan Jiménez - UX/UI con Figma: 6*0.3 + 7*0.3 + 7*0.4 = 6.70 (Aprobado)
            (
                'Juan',
                'Jiménez',
                'UX/UI con Figma',
                'Práctica 1',
                6.00,
                30
            ),
            (
                'Juan',
                'Jiménez',
                'UX/UI con Figma',
                'Práctica 2',
                7.00,
                30
            ),
            (
                'Juan',
                'Jiménez',
                'UX/UI con Figma',
                'Examen final',
                7.00,
                40
            ),
            -- Sofía Navarro - Desarrollo con Flutter: 5*0.3 + 7*0.3 + 6*0.4 = 6.00 (Aprobado)
            (
                'Sofía',
                'Navarro',
                'Desarrollo con Flutter',
                'Práctica 1',
                5.00,
                30
            ),
            (
                'Sofía',
                'Navarro',
                'Desarrollo con Flutter',
                'Práctica 2',
                7.00,
                30
            ),
            (
                'Sofía',
                'Navarro',
                'Desarrollo con Flutter',
                'Examen final',
                6.00,
                40
            ),
            -- Luis Martín - UX/UI con Figma: 3*0.3 + 5*0.3 + 4*0.4 = 4.00 (Suspenso)
            (
                'Luis',
                'Martín',
                'UX/UI con Figma',
                'Práctica 1',
                3.00,
                30
            ),
            (
                'Luis',
                'Martín',
                'UX/UI con Figma',
                'Práctica 2',
                5.00,
                30
            ),
            (
                'Luis',
                'Martín',
                'UX/UI con Figma',
                'Examen final',
                4.00,
                40
            ),
            -- Paco Bueno - Dart y Supabase: 2*0.3 + 3*0.3 + 2*0.4 = 2.30 (Suspenso)
            (
                'Paco',
                'Bueno',
                'Dart y Supabase',
                'Práctica 1',
                2.00,
                30
            ),
            (
                'Paco',
                'Bueno',
                'Dart y Supabase',
                'Práctica 2',
                3.00,
                30
            ),
            (
                'Paco',
                'Bueno',
                'Dart y Supabase',
                'Examen final',
                2.00,
                40
            ),
            -- Marta Ruiz - SQL Avanzado: 30% evaluado (7.50 provisional, sigue Activa)
            (
                'Marta',
                'Ruiz',
                'SQL Avanzado',
                'Práctica 1',
                7.50,
                30
            )
            -- Esteban Gómez - Desarrollo con Flutter: 0% evaluado (sin filas, Activa)
    ) AS v (
        nombre_est,
        apellido_est,
        nombre_curso,
        concepto,
        nota,
        peso_porcentaje
    )
    JOIN public.estudiantes e ON e.nombre = v.nombre_est
    AND e.primer_apellido = v.apellido_est
    JOIN public.cursos c ON c.nombre = v.nombre_curso
    JOIN public.matriculas m ON m.estudiante_id = e.estudiante_id
    AND m.curso_id = c.curso_id ON CONFLICT (matricula_id, concepto) DO NOTHING;