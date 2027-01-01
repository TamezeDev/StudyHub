# StudyHub — Gestión académica (Dart + Supabase + Figma)

Aplicación de consola desarrollada en **Dart** (nativo, sin Flutter) conectada a **Supabase (PostgreSQL)** y diseñada previamente en **Figma** como proyecto académico de **2º DAM**.

Permite gestionar cursos, estudiantes y matrículas con operaciones CRUD completas, consultas avanzadas, estadísticas y un módulo de **medias ponderadas y clasificación** respaldado por funciones RPC transaccionales en PostgreSQL.

## Funcionalidades principales

- **Panel resumen:** total de cursos, estudiantes, matrículas, porcentaje de aprobados y nota media.
- **CRUD completo:** gestión de matrículas, cursos y estudiantes con validaciones en consola, modelo y base de datos.
- **Consultas avanzadas:** búsqueda por nombre, filtrado por propiedad (estado, curso o categoría), ordenación `ASC`/`DESC`, vista de registros relacionados y búsqueda combinada.
- **Estadísticas académicas:** métricas globales, distribución por estado con barras por consola, desglose por curso y ranking de mejores notas.
- **Reto — Clasificación y medias ponderadas:** tabla `evaluaciones` (`1:N` con `matriculas`), validación de peso acumulado `<= 100%`, prevención de conceptos duplicados, cálculo de media provisional y cierre automático a `Aprobado` / `Suspenso` al alcanzar exactamente el `100%` mediante transacciones RPC en PostgreSQL.

## Tecnologías

- **Lenguaje:** Dart (consola)
- **Base de datos y backend:** Supabase (PostgreSQL, RLS y funciones PL/pgSQL RPC)
- **Diseño UI/UX:** Figma (prototipo interactivo)
- **Diagramación:** draw.io (Modelo Relacional, E-R, Casos de Uso y Clases UML)

## Estructura del proyecto

```text
tamayo_ezequiel_study_hub/
├── bin/
│   └── tamayo_ezequiel_study_hub.dart   # Punto de entrada
├── lib/
│   ├── menu/                            # Interfaz modular de consola
│   │   ├── menu_principal.dart
│   │   ├── menu_matriculas.dart
│   │   ├── menu_cursos.dart
│   │   ├── menu_estudiantes.dart
│   │   ├── menu_consultas.dart
│   │   ├── menu_clasificacion.dart
│   │   └── menu_helpers.dart
│   ├── models/                          # Jerarquía POO (EntidadAcademica)
│   │   ├── entidad_academica.dart
│   │   ├── curso.dart
│   │   ├── estudiante.dart
│   │   ├── matricula.dart
│   │   └── evaluacion.dart
│   ├── repositories/                    # Acceso a datos y RPC en Supabase
│   │   ├── curso_repository.dart
│   │   ├── estudiante_repository.dart
│   │   ├── matricula_repository.dart
│   │   └── evaluacion_repository.dart
│   ├── services/                        # Conexión y lógica de cálculo
│   │   ├── supabase_service.dart
│   │   ├── estadisticas_service.dart
│   │   └── clasificacion_service.dart
│   └── utils/                           # Utilidades y excepciones propias
│       ├── consola_utils.dart
│       └── ponderacion_exception.dart
├── supabase/                            # Scripts SQL de esquema, RLS, datos y reto
│   ├── consultas.sql
│   ├── datos_prueba.sql
│   ├── datos_prueba_reto_extension.sql
│   ├── funciones_rpc_reto.sql
│   ├── policies.sql
│   ├── policies_reto_extension.sql
│   ├── schema.sql
│   ├── tabla_reto_extension.sql
│   └── verificacion.sql
├── figma/                               # Capturas y enlace al prototipo
├── documentacion/                       # Diagramas, evidencias de pruebas y memoria.pdf
└── pubspec.yaml
```

## Requisitos y configuración

1. Tener instalado **Dart SDK** y un proyecto activo en **Supabase**.
2. Instalar dependencias desde la raíz del proyecto:
   ```bash
   dart pub get
   ```
3. Ejecutar los scripts SQL en el **SQL Editor** de Supabase en este orden:
   1. `supabase/schema.sql` — Tablas base (`cursos`, `estudiantes`, `matriculas`) e índices.
   2. `supabase/policies.sql` — Políticas RLS de las tablas base.
   3. `supabase/datos_prueba.sql` — Carga inicial de 5 cursos, 8 estudiantes y 10 matrículas.
   4. `supabase/tabla_reto_extension.sql` — Tabla `evaluaciones`, restricciones e índice.
   5. `supabase/policies_reto_extension.sql` — Política RLS de `evaluaciones`.
   6. `supabase/funciones_rpc_reto.sql` — Funciones RPC transaccionales y permisos `EXECUTE` para `anon`.
   7. `supabase/datos_prueba_reto_extension.sql` — Carga de las 25 evaluaciones parciales del reto.

   *(Opcionales de comprobación, ejecutables tras el paso 3 o al finalizar: `supabase/verificacion.sql` y `supabase/consultas.sql`.)*
4. Crear un archivo `.env` en la raíz a partir de `.env.example` con las credenciales de tu proyecto Supabase:
   ```env
   SUPABASE_URL=[https://tu-proyecto.supabase.co](https://tu-proyecto.supabase.co)
   SUPABASE_ANON_KEY=tu_clave_anon_publica
   ```
   *(El archivo `.env` está excluido en `.gitignore` y nunca debe subirse al repositorio.)*


## Ejecución

```bash
dart analyze
dart run bin/tamayo_ezequiel_study_hub.dart
```

