-- POLÍTICAS DE SEGURIDAD (RLS)
ALTER TABLE public.cursos ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.estudiantes ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.matriculas ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "acceso_academico_cursos" ON public.cursos;

CREATE POLICY "acceso_academico_cursos" ON public.cursos FOR ALL TO anon USING (true)
WITH
    CHECK (true);

DROP POLICY IF EXISTS "acceso_academico_estudiantes" ON public.estudiantes;

CREATE POLICY "acceso_academico_estudiantes" ON public.estudiantes FOR ALL TO anon USING (true)
WITH
    CHECK (true);

DROP POLICY IF EXISTS "acceso_academico_matriculas" ON public.matriculas;

CREATE POLICY "acceso_academico_matriculas" ON public.matriculas FOR ALL TO anon USING (true)
WITH
    CHECK (true);