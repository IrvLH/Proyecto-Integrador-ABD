# Proyecto Integrador ABD

Repositorio público del Proyecto Integrador de Administración de Bases de Datos.

## Estructura

```text
proyecto-integrador-abd/
├── README.md
├── .gitattributes
├── 01_restauracion/
│   ├── AdventureWorks2014.bak
│   ├── adventureworks2008_schema.gif
│   ├── 01_restore_adventureworks.sql
│   └── 02_limpieza_objetos.sql
├── 02_seguridad_usuarios/
│   └── 01_logins_y_roles.sql
├── 03_programacion_tsql/
│   ├── 01_funciones_escalares.sql
│   ├── 02_vistas.sql
│   ├── 03_spi_employee.sql
│   ├── 04_spu_employee.sql
│   ├── 05_spd_employee.sql
│   ├── 06_sps_employee.sql
│   ├── 07_spi_product.sql
│   ├── 08_spu_product.sql
│   ├── 09_spd_product.sql
│   ├── 10_sps_product.sql
│   ├── 11_spi_customer.sql
│   ├── 12_spu_customer.sql
│   ├── 13_spd_customer.sql
│   └── 14_sps_customer.sql
├── 04_respaldos_recuperacion/
│   └── 01_rutina_respaldos.sql
├── 05_notebooks/
│   ├── 01_test_transactions.ipynb
│   ├── 02_test_selects.ipynb
│   ├── 03_simulacro_restauracion.ipynb
│   └── 04_pruebas_permisos.ipynb
└── 06_entrega_final/
    └── seccion_5_restauracion_respaldos.md
```

## Integrantes
- Pendiente de completar con los nombres del equipo.

## Requisitos
- Microsoft SQL Server y permisos para restaurar bases de datos.
- SQL Server Management Studio o Visual Studio Code.
- Extensión MSSQL para VS Code y soporte de Jupyter Notebooks.
- Respaldo AdventureWorks2014 y archivos de evidencia del equipo.

## Guía rápida de despliegue
1. Coloca el respaldo `AdventureWorks2014.bak` en una ruta accesible para el servicio de SQL Server.
2. Revisa y ejecuta `01_restauracion/01_restore_adventureworks.sql`; ajusta las rutas físicas del respaldo y los archivos de datos según tu entorno.
3. Ejecuta `01_restauracion/02_limpieza_objetos.sql` después de verificar qué objetos se eliminarán.
4. Ejecuta los scripts de `02_seguridad_usuarios/` con una cuenta administrativa y cambia las credenciales de ejemplo antes de usarlos.
5. Ejecuta los scripts de `03_programacion_tsql/` en orden.
6. Configura y ejecuta `04_respaldos_recuperacion/01_rutina_respaldos.sql`; ajusta las rutas de destino y verifica el modelo de recuperación.
7. Abre los notebooks de `05_notebooks/` en VS Code, selecciona el kernel y configura la conexión a SQL Server.
8. Integra la sección 5 del reporte en el documento final del equipo y valida todas las pruebas antes de entregar.

## Archivos de restauración y entrega

- Los scripts de restauración y limpieza están en `01_restauracion/`.
- La rutina de respaldos está en `04_respaldos_recuperacion/01_rutina_respaldos.sql`.
- El simulacro de restauración está en `05_notebooks/03_simulacro_restauracion.ipynb`.
- La sección redactada de restauración y respaldos está en `06_entrega_final/seccion_5_restauracion_respaldos.md`.
- El respaldo `AdventureWorks2014.bak`, la imagen `adventureworks2008_schema.gif` y el PDF consolidado `reporte-final.pdf` todavía deben incorporarse cuando estén disponibles en el repositorio.

## Subir el respaldo con Git LFS

El archivo `.gitattributes` configura los archivos `.bak` para Git LFS. Una vez que el respaldo esté disponible en tu equipo, ejecuta desde la raíz del repositorio:

```bash
git lfs install
git add .gitattributes
git add 01_restauracion/AdventureWorks2014.bak
git commit -m "Agregar respaldo AdventureWorks2014"
git push origin main
```

No sustituyas el respaldo por un archivo vacío ni por un puntero LFS creado manualmente. El objeto real debe cargarse mediante Git LFS.

## Consideraciones
- No subas contraseñas reales, cadenas de conexión con secretos ni datos personales.
- Verifica las licencias y condiciones de distribución del respaldo AdventureWorks antes de compartirlo públicamente.
- Los scripts y notebooks deben ejecutarse y validarse en la instancia SQL Server del equipo antes de considerar terminada la entrega.
