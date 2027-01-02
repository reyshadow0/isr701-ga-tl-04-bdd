# GA-TL-04 · Esquema de fragmentación y replicación de BDD (grupo CLQR)

Aplicaciones Distribuidas (ISR-701), UTEQ · Paralelo B, 2026–2027.

Integrantes: Castro Coello Mario Sebastián · Loor Suárez Steffanny del Rocío · Quintero Rico Luis David ·
Rivas Piloso Dayver Yahir.

Diseño de cómo se repartirían las tablas `solicitudes` y `notificaciones` del Proyecto Fin de Curso (sistema de gestión
de pre-sustentaciones) entre tres nodos. Las tablas salen del código de la práctica de la Unidad 2, que está en
[`reyshadow0/isr701-pe-u2`](https://github.com/reyshadow0/isr701-pe-u2). Ese código sigue usando un PostgreSQL por
servicio.

El reparto se puede probar con Docker en tres nodos: los pasos están en
[`docs/tl04/pruebas/README.md`](docs/tl04/pruebas/README.md).

## Documento

- Compilador: `pdflatex`, con `biber` para las referencias (`biblatex`, estilo `ieee`).
- Archivo principal: `docs/tl04/main.tex`. Cada sección está en `docs/tl04/secciones/`.
- Orden de comandos:

```powershell
cd docs/tl04
pdflatex main
biber main
pdflatex main
pdflatex main
```

- Dependencias: MiKTeX o TeX Live con `babel` (spanish), `booktabs`, `tabularx`, `float`, `titlesec`, `caption`, `tikz`, `microtype`,
  `csquotes`, `biblatex` y `hyperref`.

| Archivo en `docs/tl04/` | Integrante |
|---|---|
| `main.tex`, `referencias.bib`, `secciones/00-alcance.tex`, `05-diagrama.tex`, `06-aportes-ia.tex` | Mario Castro |
| `secciones/01-consultas.tex`, `secciones/04-cap-pacelc.tex` | Steffanny Loor |
| `secciones/02-fragmentacion.tex` | Luis Quintero |
| `secciones/03-asignacion.tex` | Dayver Rivas |
