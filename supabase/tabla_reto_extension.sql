-- Tabla de evaluaciones parciales (relación 1:N con matriculas)
CREATE TABLE
    IF NOT EXISTS public.evaluaciones (
        evaluacion_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
        matricula_id BIGINT NOT NULL REFERENCES public.matriculas (matricula_id) ON DELETE CASCADE,
        concepto VARCHAR(100) NOT NULL,
        nota NUMERIC(4, 2) NOT NULL,
        peso_porcentaje INTEGER NOT NULL,
        fecha_evaluacion DATE NOT NULL DEFAULT CURRENT_DATE,
        CONSTRAINT uq_evaluacion_matricula_concepto UNIQUE (matricula_id, concepto),
        CONSTRAINT chk_evaluacion_concepto_no_vacio CHECK (length (btrim (concepto)) > 0),
        CONSTRAINT chk_evaluacion_nota_rango CHECK (
            nota >= 0
            AND nota <= 10
        ),
        CONSTRAINT chk_evaluacion_peso_rango CHECK (
            peso_porcentaje >= 1
            AND peso_porcentaje <= 100
        )
    );

CREATE INDEX IF NOT EXISTS idx_evaluaciones_matricula_id ON public.evaluaciones (matricula_id);