-- StudyHub - Datos de prueba
INSERT INTO
    public.cursos (nombre, categoria, horas, plazas)
VALUES
    ('Dart y Supabase', 'Programación', 60, 20),
    ('UX/UI con Figma', 'Diseño', 40, 25),
    ('SQL Avanzado', 'Bases de Datos', 50, 15),
    ('Java Backend', 'Programación', 80, 20),
    ('Desarrollo con Flutter', 'Móvil', 70, 18);

INSERT INTO
    public.estudiantes (
        nombre,
        primer_apellido,
        segundo_apellido,
        email,
        fecha_alta
    )
VALUES
    (
        'Ana',
        'López',
        'Martín',
        'ana.lopez@studyhub.es',
        '2026-01-05'
    ),
    (
        'Luis',
        'Martín',
        'Sánchez',
        'luis.martin@studyhub.es',
        '2026-01-06'
    ),
    (
        'Marta',
        'Ruiz',
        'García',
        'marta.ruiz@studyhub.es',
        '2026-01-07'
    ),
    (
        'Carlos',
        'Pérez',
        'Gómez',
        'carlos.perez@studyhub.es',
        '2026-01-08'
    ),
    (
        'Paco',
        'Bueno',
        'Herrera',
        'paco.bueno@studyhub.es',
        '2026-01-09'
    ),
    (
        'Juan',
        'Jiménez',
        'Díaz',
        'juan.jimenez@studyhub.es',
        '2026-01-10'
    ),
    (
        'Esteban',
        'Gómez',
        'Romero',
        'esteban.gomez@studyhub.es',
        '2026-01-10'
    ),
    (
        'Sofía',
        'Navarro',
        'Torres',
        'sofia.navarro@studyhub.es',
        '2026-01-11'
    );

INSERT INTO
    public.matriculas (
        curso_id,
        estudiante_id,
        fecha_matricula,
        nota_final,
        estado
    )
VALUES
    -- 7 filas visibles en el Listado de Figma
    (
        (
            SELECT
                curso_id
            FROM
                public.cursos
            WHERE
                nombre = 'Dart y Supabase'
        ),
        (
            SELECT
                estudiante_id
            FROM
                public.estudiantes
            WHERE
                email = 'ana.lopez@studyhub.es'
        ),
        '2026-01-12',
        8.00,
        'Aprobado'
    ),
    (
        (
            SELECT
                curso_id
            FROM
                public.cursos
            WHERE
                nombre = 'UX/UI con Figma'
        ),
        (
            SELECT
                estudiante_id
            FROM
                public.estudiantes
            WHERE
                email = 'luis.martin@studyhub.es'
        ),
        '2026-01-14',
        4.00,
        'Suspenso'
    ),
    (
        (
            SELECT
                curso_id
            FROM
                public.cursos
            WHERE
                nombre = 'SQL Avanzado'
        ),
        (
            SELECT
                estudiante_id
            FROM
                public.estudiantes
            WHERE
                email = 'marta.ruiz@studyhub.es'
        ),
        '2026-01-15',
        NULL,
        'Activa'
    ),
    (
        (
            SELECT
                curso_id
            FROM
                public.cursos
            WHERE
                nombre = 'Java Backend'
        ),
        (
            SELECT
                estudiante_id
            FROM
                public.estudiantes
            WHERE
                email = 'carlos.perez@studyhub.es'
        ),
        '2026-01-16',
        7.30,
        'Aprobado'
    ),
    (
        (
            SELECT
                curso_id
            FROM
                public.cursos
            WHERE
                nombre = 'Dart y Supabase'
        ),
        (
            SELECT
                estudiante_id
            FROM
                public.estudiantes
            WHERE
                email = 'paco.bueno@studyhub.es'
        ),
        '2026-01-17',
        2.30,
        'Suspenso'
    ),
    (
        (
            SELECT
                curso_id
            FROM
                public.cursos
            WHERE
                nombre = 'UX/UI con Figma'
        ),
        (
            SELECT
                estudiante_id
            FROM
                public.estudiantes
            WHERE
                email = 'juan.jimenez@studyhub.es'
        ),
        '2026-01-18',
        6.70,
        'Aprobado'
    ),
    (
        (
            SELECT
                curso_id
            FROM
                public.cursos
            WHERE
                nombre = 'Desarrollo con Flutter'
        ),
        (
            SELECT
                estudiante_id
            FROM
                public.estudiantes
            WHERE
                email = 'esteban.gomez@studyhub.es'
        ),
        '2026-01-19',
        NULL,
        'Activa'
    ),
    -- 3 matrículas adicionales (las que quedaban bajo el scroll)
    (
        (
            SELECT
                curso_id
            FROM
                public.cursos
            WHERE
                nombre = 'Desarrollo con Flutter'
        ),
        (
            SELECT
                estudiante_id
            FROM
                public.estudiantes
            WHERE
                email = 'sofia.navarro@studyhub.es'
        ),
        '2026-01-20',
        6.00,
        'Aprobado'
    ),
    (
        (
            SELECT
                curso_id
            FROM
                public.cursos
            WHERE
                nombre = 'SQL Avanzado'
        ),
        (
            SELECT
                estudiante_id
            FROM
                public.estudiantes
            WHERE
                email = 'ana.lopez@studyhub.es'
        ),
        '2026-01-21',
        6.70,
        'Aprobado'
    ),
    (
        (
            SELECT
                curso_id
            FROM
                public.cursos
            WHERE
                nombre = 'Desarrollo con Flutter'
        ),
        (
            SELECT
                estudiante_id
            FROM
                public.estudiantes
            WHERE
                email = 'carlos.perez@studyhub.es'
        ),
        '2026-01-22',
        7.00,
        'Aprobado'
    );