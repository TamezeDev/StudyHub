-- Función 1 RPC transaccional: registrar evaluación y recalcular matrícula
CREATE OR REPLACE FUNCTION public.registrar_evaluacion_ponderada(
    p_matricula_id      BIGINT,
    p_concepto          TEXT,
    p_nota              NUMERIC,
    p_peso_porcentaje   INTEGER,
    p_fecha_evaluacion  DATE DEFAULT CURRENT_DATE
)
RETURNS JSONB
LANGUAGE plpgsql
AS $$
DECLARE
    v_concepto           TEXT := btrim(COALESCE(p_concepto, ''));
    v_peso_actual        INTEGER;
    v_peso_nuevo         INTEGER;
    v_evaluacion_id      BIGINT;
    v_media_provisional  NUMERIC(4, 2);
    v_nota_final         NUMERIC(4, 2);
    v_estado_final       TEXT;
    v_cerrada            BOOLEAN;
BEGIN
    -- Validaciones básicas de entrada
    IF v_concepto = '' THEN
        RAISE EXCEPTION 'El concepto de la evaluación no puede estar vacío.'
            USING ERRCODE = '22023';
    END IF;

    IF p_nota IS NULL OR p_nota < 0 OR p_nota > 10 THEN
        RAISE EXCEPTION 'La nota debe estar entre 0 y 10.'
            USING ERRCODE = '22023';
    END IF;

    IF p_peso_porcentaje IS NULL OR p_peso_porcentaje < 1 OR p_peso_porcentaje > 100 THEN
        RAISE EXCEPTION 'El peso porcentual debe estar entre 1 y 100.'
            USING ERRCODE = '22023';
    END IF;

    -- Bloquea la fila de la matrícula para garantizar integridad transaccional
    PERFORM 1
    FROM public.matriculas
    WHERE matricula_id = p_matricula_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No existe ninguna matrícula con ID %.', p_matricula_id
            USING ERRCODE = 'P0002';
    END IF;

    -- Evita conceptos duplicados sin distinguir mayúsculas/minúsculas
    IF EXISTS (
        SELECT 1
        FROM public.evaluaciones
        WHERE matricula_id = p_matricula_id
          AND lower(btrim(concepto)) = lower(v_concepto)
    ) THEN
        RAISE EXCEPTION 'Ya existe una evaluación con el concepto "%" en la matrícula #%.',
            v_concepto, p_matricula_id
            USING ERRCODE = '23505';
    END IF;

    -- Comprueba que la suma de pesos no supere el 100%
    SELECT COALESCE(SUM(peso_porcentaje), 0)
    INTO v_peso_actual
    FROM public.evaluaciones
    WHERE matricula_id = p_matricula_id;

    v_peso_nuevo := v_peso_actual + p_peso_porcentaje;

    IF v_peso_nuevo > 100 THEN
        RAISE EXCEPTION 'El peso total supera el 100%% (actual: % + % = %). Operación cancelada.',
            v_peso_actual || '%',
            p_peso_porcentaje || '%',
            v_peso_nuevo || '%'
            USING ERRCODE = '23514';
    END IF;

    -- Inserta la evaluación parcial
    INSERT INTO public.evaluaciones (
        matricula_id, concepto, nota, peso_porcentaje, fecha_evaluacion
    )
    VALUES (
        p_matricula_id,
        v_concepto,
        round(p_nota, 2),
        p_peso_porcentaje,
        COALESCE(p_fecha_evaluacion, CURRENT_DATE)
    )
    RETURNING evaluacion_id INTO v_evaluacion_id;

    -- Calcula la media provisional y la nota final ponderada
    SELECT
        round(SUM(nota * peso_porcentaje) / SUM(peso_porcentaje), 2),
        round(SUM(nota * peso_porcentaje) / 100.0, 2)
    INTO v_media_provisional, v_nota_final
    FROM public.evaluaciones
    WHERE matricula_id = p_matricula_id;

    -- Solo cierra la matrícula cuando el acumulado alcanza exactamente el 100%
    IF v_peso_nuevo = 100 THEN
        v_estado_final := CASE WHEN v_nota_final >= 5 THEN 'Aprobado' ELSE 'Suspenso' END;
        v_cerrada := TRUE;

        UPDATE public.matriculas
        SET nota_final = v_nota_final,
            estado = v_estado_final
        WHERE matricula_id = p_matricula_id;
    ELSE
        v_estado_final := 'Activa';
        v_nota_final := NULL;
        v_cerrada := FALSE;

        UPDATE public.matriculas
        SET nota_final = NULL,
            estado = 'Activa'
        WHERE matricula_id = p_matricula_id;
    END IF;

    RETURN jsonb_build_object(
        'evaluacion_id', v_evaluacion_id,
        'matricula_id', p_matricula_id,
        'concepto', v_concepto,
        'nota', round(p_nota, 2),
        'peso_porcentaje', p_peso_porcentaje,
        'peso_acumulado', v_peso_nuevo,
        'peso_restante', 100 - v_peso_nuevo,
        'media_provisional', v_media_provisional,
        'nota_final', v_nota_final,
        'estado', v_estado_final,
        'matricula_cerrada', v_cerrada
    );
END;
$$;

-- Función 2 RPC transaccional: eliminar evaluación y reabrir matrícula si baja del 100%
CREATE OR REPLACE FUNCTION public.eliminar_evaluacion_ponderada(
    p_evaluacion_id BIGINT
)
RETURNS JSONB
LANGUAGE plpgsql
AS $$
DECLARE
    v_matricula_id       BIGINT;
    v_peso_acumulado     INTEGER;
    v_media_provisional  NUMERIC(4, 2);
BEGIN
    SELECT matricula_id
    INTO v_matricula_id
    FROM public.evaluaciones
    WHERE evaluacion_id = p_evaluacion_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No existe ninguna evaluación con ID %.', p_evaluacion_id
            USING ERRCODE = 'P0002';
    END IF;

    PERFORM 1
    FROM public.matriculas
    WHERE matricula_id = v_matricula_id
    FOR UPDATE;

    DELETE FROM public.evaluaciones
    WHERE evaluacion_id = p_evaluacion_id;

    SELECT
        COALESCE(SUM(peso_porcentaje), 0),
        CASE
            WHEN COALESCE(SUM(peso_porcentaje), 0) = 0 THEN NULL
            ELSE round(SUM(nota * peso_porcentaje) / SUM(peso_porcentaje), 2)
        END
    INTO v_peso_acumulado, v_media_provisional
    FROM public.evaluaciones
    WHERE matricula_id = v_matricula_id;

    -- Al eliminar cualquier parcial de una matrícula al 100%, vuelve a quedar Activa
    UPDATE public.matriculas
    SET nota_final = NULL,
        estado = 'Activa'
    WHERE matricula_id = v_matricula_id;

    RETURN jsonb_build_object(
        'evaluacion_id', p_evaluacion_id,
        'matricula_id', v_matricula_id,
        'peso_acumulado', v_peso_acumulado,
        'peso_restante', 100 - v_peso_acumulado,
        'media_provisional', v_media_provisional,
        'estado', 'Activa'
    );
END;
$$;

GRANT EXECUTE ON FUNCTION public.registrar_evaluacion_ponderada(BIGINT, TEXT, NUMERIC, INTEGER, DATE) TO anon;
GRANT EXECUTE ON FUNCTION public.eliminar_evaluacion_ponderada(BIGINT) TO anon;