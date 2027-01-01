-- Seguridad RLS (mismo criterio que policies.sql)
ALTER TABLE public.evaluaciones ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "acceso_academico_evaluaciones" ON public.evaluaciones;

CREATE POLICY "acceso_academico_evaluaciones" ON public.evaluaciones FOR ALL TO anon USING (true)
WITH
    CHECK (true);