# Del dato crudo a una base lista para decidir
### Proyecto de datos con Python y SQL sobre los Centros de Atención Turística (CAT) de la Ciudad de Buenos Aires

Partí de registros públicos desordenados y armé un flujo completo: **limpieza con Python (Pandas)**, **modelado y consultas con SQL** y **visualización en tableros**. Este proyecto muestra cómo trabajo con datos reales, con errores e inconsistencias, hasta dejarlos listos para responder preguntas.

---

## Qué demuestra este proyecto

| Habilidad | Cómo la apliqué |
|---|---|
| **Python (Pandas)** | Limpié 174.812 registros y 20 columnas: seleccioné y renombré variables, unifiqué la procedencia, normalicé nombres con diccionarios de equivalencias y clasifiqué texto libre con `np.select` |
| **SQL** | Armé un modelo relacional de 5 tablas y resolví consultas con `JOIN` de varios niveles, `GROUP BY`, `HAVING` y `CASE` |
| **Calidad de datos** | Unifiqué casi 40 variantes del nombre de los CAT en 10 puntos, normalicé países escritos de distintas formas y completé barrios y comunas faltantes |
| **Visualización** | Tablero interactivo en Looker Studio y gráficos de barras en Python; Power BI en planificación |
| **Comunicación** | Cada módulo está documentado paso a paso, con sus capturas y comentarios |

---

## Datos de partida

- **Fuente:** [Encuesta en los Centros de Atención Turística (CAT) 2017-2018, Gobierno de la Ciudad de Buenos Aires](https://data.buenosaires.gob.ar/sl/dataset/encuesta-centros-atencion-turistica-cat/resource/juqdkmgo-942-resource). Descargada el 18/09/2026.
- **Licencia:** [COMPLETAR]
- **Volumen:** 341.700 registros (2016-2019) en el primer análisis y 174.812 (2017-2018) en el pipeline de Python
- **Herramientas:** Python, SQL, Looker Studio, Excel y Power BI

---

## Los módulos

### 1. Primer análisis visual (Looker Studio y Excel)
Exploré los 341.700 registros de 2016-2019 y armé un tablero interactivo para ver qué consultan los visitantes.
[Ver tablero](https://datastudio.google.com/reporting/7210dc12-294b-4bff-aedd-70c684c9fb97) · [Publicación en LinkedIn](https://www.linkedin.com/posts/tomasggalvezvera_prestigio-internacional-vs-datos-reales-ugcPost-7482594738542632960-fFCJ/)

### 2. Base de datos relacional y consultas (SQL) · en desarrollo
Convertí la encuesta CAT 2017 (1.999 registros y 4.044 pasajeros) en un modelo de 5 tablas (`visitas`, `cat`, `barrios`, `comunas`, `paises`) y resolví consultas de complejidad creciente, desde un `SELECT` simple hasta clasificaciones con `CASE`:

- `JOIN` para relacionar puntos CAT, barrios, comunas y países de procedencia
- `GROUP BY` con funciones de agregación (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`)
- `HAVING` para filtrar países con más de 100 visitas
- `CASE` para clasificar países según su volumen de visitas (baja, media y alta)

**Resultado:** CAT Florida es el punto con más actividad: 975 visitas y 1.812 pasajeros, casi la mitad de los registros de 2017. Argentina (747 visitas) y Brasil (390) son los países con más consultas.

```sql
SELECT p.pais, COUNT(*) AS cantidad_visitas,
  CASE
    WHEN COUNT(*) < 20 THEN 'Baja'
    WHEN COUNT(*) BETWEEN 20 AND 50 THEN 'Media'
    ELSE 'Alta'
  END AS categoria
FROM visitas v
JOIN paises p ON v.id_pais = p.id_pais
GROUP BY p.pais
ORDER BY cantidad_visitas DESC;
```

[Trabajo práctico con capturas](./SQL_Trabajo_Practico.docx) · [Script SQL completo](./trabajo_practico_sql.sql)

### 3. Limpieza automatizada (Python y Pandas) · en desarrollo
Un notebook que toma las 174.812 encuestas de 2017-2018 y las deja listas para analizar:

- Selecciona y renombra las variables de interés
- Unifica en un solo campo la procedencia, que venía repartida en tres columnas
- Reduce casi 40 variantes de nombre de CAT a 10 puntos (por ejemplo, `Florida2` y `Florida (Unauthenticated)` pasan a `Florida`)
- Normaliza nombres de países con un diccionario de equivalencias (por ejemplo, *Holanda* y *Países Bajos*)
- Convierte el texto libre de `motivo_consulta` en 9 categorías
- Completa barrios y comunas faltantes a partir del punto CAT

```python
# País: primero el extranjero; si falta, "otro país"; si falta y hay provincia, Argentina
df2['pais'] = df2['pais_extranjero'].fillna(df2['otro_pais_extranjero'])
df2.loc[df2['pais'].isna() & df2['provincia_argentina'].notna(), 'pais'] = 'Argentina'

# Motivo de consulta: texto libre a categorías
col_motivo = df2['motivo_consulta'].astype(str).str.lower()
condiciones = [
    col_motivo.str.contains('mapa', na=False),
    col_motivo.str.contains('orientacio|orientación', na=False),
    col_motivo.str.contains('sube', na=False),
    # ...
]
opciones = ['Mapas', 'Orientacion', 'Sube']  # ...
df2['motivo_consulta'] = np.select(condiciones, opciones, default='Otro')
```

[Ver el código](./python/analisis_cat.py)

### 4. Tablero ejecutivo (Power BI y DAX) · planificado
Modelo en estrella y métricas en DAX para presentar resultados a personas sin formación técnica.

---

## Resultados con la base limpia

Con los datos ya depurados, el 57,3 % de las consultas corresponde a visitantes residentes en el exterior y el 41,8 % a residentes en Argentina (el 0,9 % restante no tiene dato).

El motivo de consulta, clasificado por palabras clave, muestra qué buscan quienes se acercan a un CAT:

| Motivo | Consultas | % |
|---|---|---|
| Mapas | 106.798 | 61,1 % |
| Orientación | 38.351 | 21,9 % |
| Otro | 19.377 | 11,1 % |
| Instalaciones | 5.299 | 3,0 % |
| Sube | 4.287 | 2,5 % |
| Parques, cultura, tango y alojamiento | 700 | 0,4 % |

La mayor parte de la demanda es logística: mapas y orientación suman el 83 % de las consultas.

---

## Próximos pasos

- Terminar el pipeline de Python y exportar la base depurada
- Construir el tablero de Power BI
- Unificar los recortes de datos de los distintos módulos en una sola base

> Los módulos usan períodos distintos (2016-2019, 2017 y 2017-2018), por lo que sus cifras no se comparan entre sí. Los datos describen solo a quienes se acercaron a un CAT.
