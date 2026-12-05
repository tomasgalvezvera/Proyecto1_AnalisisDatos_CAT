# Del dato crudo a una base lista para decidir
### Proyecto de datos con Xlsx, Python y SQL sobre los Centros de Atención Turística (CAT) de la Ciudad de Buenos Aires

Partí de registros públicos desordenados y armé un flujo completo: **limpieza con Python (Pandas)**, **modelado y consultas con SQL** y **visualización en tableros**. Este proyecto muestra cómo trabajo con datos reales, con errores e inconsistencias, hasta dejarlos listos para responder preguntas.

---

## Qué demuestra este proyecto

| Habilidad | Cómo la apliqué |
|---|---|
| **Python (Pandas)** | Limpié 174.812 registros: seleccioné y renombré variables, unifiqué la procedencia, normalicé nombres con diccionarios de equivalencias y clasifiqué texto libre con `np.select` |
| **SQL** | Armé un modelo relacional de 5 tablas y resolví consultas con `JOIN` de varios niveles, `GROUP BY`, `HAVING` y `CASE`, más controles de integridad |
| **Calidad de datos** | Unifiqué casi 40 variantes del nombre de los CAT en 10 puntos, normalicé países escritos de distintas formas y completé barrios y comunas faltantes |
| **Visualización** | Tablero interactivo en Looker Studio y gráficos de barras en Python; Power BI en planificación |
| **Comunicación** | Cada módulo está documentado paso a paso, con sus capturas y comentarios |

---

## Datos de partida

| | |
|---|---|
| **Dataset** | [Encuesta en los Centros de Atención Turística (CAT)](https://data.buenosaires.gob.ar/dataset/encuesta-centros-atencion-turistica-cat) |
| **Responsable** | Ministerio de Desarrollo Económico · Ente de Turismo de la Ciudad de Buenos Aires · Dirección General Comunicación y Observatorio Turístico |
| **Publicación** | 10/05/2021 (frecuencia de actualización: histórico) |
| **Descarga** | 18/09/2026 |
| **Licencia** | CC BY 2.5 AR |
| **Volumen** | 341.700 registros (2016-2019) en el primer análisis y 174.812 (2017-2018) en el pipeline de Python |
| **Herramientas** | Python, SQL (MySQL), Looker Studio y Excel (Power BI en planificación) |

> **Aviso sobre los datos:** este proyecto modifica los datos originales (limpieza, normalización y clasificación). Los datos originales no se incluyen en el repositorio; ver [Cómo reproducirlo](#cómo-reproducirlo).

---

## Estructura del repositorio

```
Proyecto1_AnalisisDatos_CAT/
├── INICIO/
│   ├── README.md                    # este archivo
│   └── requirements.txt             # dependencias de Python
├── PYTHON/
│   └── Base2017-2018.ipynb          # Módulo 3: limpieza con Pandas
└── SQL_Consultas/
    ├── SQL_Trabajo_Practico.pdf     # Módulo 2: trabajo práctico con capturas
    └── trabajo_practico_sql.sql     # Módulo 2: consultas y controles
```

---

## Los módulos

### 1. Primer análisis visual (Looker Studio y Excel)
Este módulo nació como trabajo final de un curso de estadística. Usa una base distinta a la de los módulos 2 y 3 (341.700 registros de 2016-2019), elegida para poder comparar la demanda entre varios años. Preparé los datos en Excel y los pasé a Looker Studio para tener un mejor análisis, y armé un tablero interactivo para ver qué consultan los visitantes. Este primer análisis, hecho con pasos manuales, me llevó a encarar los módulos siguientes con procesos más dinámicos, que ahorran tiempo y se pueden repetir: SQL para consultar y Python para limpiar de forma automatizada.

[Ver tablero](https://datastudio.google.com/reporting/7210dc12-294b-4bff-aedd-70c684c9fb97) · [Publicación en LinkedIn](https://www.linkedin.com/posts/tomasggalvezvera_prestigio-internacional-vs-datos-reales-ugcPost-7482594738542632960-fFCJ/)

### 2. Base de datos relacional y consultas (SQL) · en desarrollo
Convertí la encuesta CAT 2017 (1.999 registros y 4.044 pasajeros) en un modelo de 5 tablas (`visitas`, `cat`, `barrios`, `comunas`, `paises`) y resolví consultas de complejidad creciente, desde un `SELECT` simple hasta clasificaciones con `CASE`:

- `JOIN` para relacionar puntos CAT, barrios, comunas y países de procedencia
- `GROUP BY` con funciones de agregación (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`)
- `HAVING` para filtrar países con más de 100 visitas
- `CASE` para clasificar países según su volumen de visitas (baja, media y alta)
- Controles de integridad: visitas con claves nulas, coherencia entre comuna de la visita y comuna del barrio, y totales que cierran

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

[Trabajo práctico con capturas](../SQL_Consultas/SQL_Trabajo_Practico.pdf) · [Script con las consultas](../SQL_Consultas/trabajo_practico_sql.sql)

### 3. Limpieza automatizada (Python y Pandas) · en desarrollo
Un notebook que toma las 174.812 encuestas de 2017-2018 y las deja listas para analizar. Cada paso trabaja sobre una copia (`df2`) y la base original no se modifica:

1. Selecciona y renombra las variables de interés
2. Unifica en un solo campo la procedencia, que venía repartida en tres columnas
3. Pasa barrio, comuna, país y CAT a formato Nombre Propio
4. Reduce casi 40 variantes de nombre de CAT a 10 puntos (por ejemplo, `Florida2` y `Florida (Unauthenticated)` pasan a `Florida`)
5. Normaliza nombres de países con un diccionario de equivalencias (por ejemplo, *Holanda* y *Países Bajos*)
6. Convierte el texto libre de `motivo_consulta` en 9 categorías
7. Completa barrios y comunas faltantes a partir del punto CAT
8. Controles de calidad, gráficos, cifras resumen (las de la sección siguiente) y exportación opcional a CSV

```python
# País (simplificado): primero el extranjero; si falta, "otro país";
# si ambos faltan y hay provincia, Argentina
df2['pais'] = df2['pais_extranjero'].fillna(df2['otro_pais_extranjero'])
df2.loc[df2['pais'].isna() & df2['provincia_argentina'].notna(), 'pais'] = 'Argentina'

# Motivo de consulta: texto libre a categorías (gana la primera condición que se cumple)
col_motivo = df2['motivo_consulta'].astype(str).str.lower()
condiciones = [
    col_motivo.str.contains('mapa', na=False),
    col_motivo.str.contains('orientacio|orientación', na=False),
    col_motivo.str.contains('sube', na=False),
    # ...
]
opciones = ['Mapas', 'Orientacion', 'Sube']  # ...
df2['motivo_consulta'] = np.select(condiciones, opciones, default='Otro')
df2.loc[df['motivo_consulta'].isna(), 'motivo_consulta'] = None  # los nulos originales siguen nulos
```

[Ver el notebook](../PYTHON/Base2017-2018.ipynb)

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

## Resumen de los módulos

| Módulo | Período | Registros | Herramienta | Dónde está | Estado |
|---|---|---|---|---|---|
| 1. Primer análisis visual | 2016-2019 | 341.700 | Looker Studio, Excel | Tablero en Looker Studio (enlace en el módulo 1) | Completo |
| 2. SQL | 2017 | 1.999 | SQL (MySQL) | `SQL_Consultas/trabajo_practico_sql.sql` | En desarrollo |
| 3. Limpieza con Pandas | 2017-2018 | 174.812 | Python | `PYTHON/Base2017-2018.ipynb` | En desarrollo |
| 4. Tablero ejecutivo | — | — | Power BI, DAX | — | Planificado |

---

## Decisiones y límites de la limpieza

- **Clasificación del motivo:** se hace por palabras clave y es excluyente. Si una consulta menciona "mapa" y "sube", cuenta solo como *Mapas*, porque el orden de las condiciones importa. La clasificación no fue validada contra una muestra revisada a mano.
- **Variantes `(Authenticated As ...)` del CAT:** se asignan al punto nombrado antes del paréntesis. Por ejemplo, `Retiro (Authenticated As Aeroparque)` pasa a *Retiro*.
- **Barrio y comuna:** solo se completan para Recoleta, Puerto Madero, Florida y Plaza San Martín, que tienen ubicación fija. En los demás puntos se respeta el dato original.
- **Alcance:** los datos describen solo a quienes se acercaron a un CAT. Los módulos usan períodos distintos (ver tabla de arriba), por lo que sus cifras no se comparan entre sí.

---

## Cómo reproducirlo

1. Cloná el repositorio e instalá las dependencias:
   ```bash
   pip install -r INICIO/requirements.txt
   ```
2. Descargá el CSV de la encuesta 2017-2018 desde el [portal de datos abiertos](https://data.buenosaires.gob.ar/dataset/encuesta-centros-atencion-turistica-cat) y guardalo como `resultado-de-encuestas-2017-2018.csv` en la carpeta `PYTHON/`. No se incluye en el repo por su tamaño.
3. Abrí `PYTHON/Base2017-2018.ipynb` y ejecutá las celdas en orden. También corre en Google Colab: si el archivo no está, el notebook abre el cuadro para subirlo.
4. Para guardar la base limpia, poné `EXPORTAR = True` en la sección 1. Se genera `datos_cat_2017_2018_limpio.csv`.
5. El módulo 2 necesita MySQL con las 5 tablas ya cargadas: `SQL_Consultas/trabajo_practico_sql.sql` contiene las consultas y los controles, no la creación de las tablas.

`requirements.txt` mínimo: `pandas`, `numpy`, `matplotlib`, `jupyter`.

---

## Próximos pasos

- Terminar el pipeline de Python y exportar la base depurada
- Construir el tablero de Power BI
- Unificar los recortes de datos de los distintos módulos en una sola base

---

## Autor

**Tomás Gabriel Gálvez Vera** · [LinkedIn](https://linkedin.com/in/tomasggalvezvera) · [Portfolio en GitHub](https://github.com/tomasgalvezvera/tomasgalvezvera-data-analytics-portfolio)
