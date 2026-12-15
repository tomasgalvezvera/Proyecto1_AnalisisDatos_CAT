/* =============================================================================
   TRABAJO PRÁCTICO SQL · Centros de Atención Turística (CAT) · GCBA 2017
   Autor:   Tomás Gabriel Gálvez Vera
   Motor:   MySQL (MySQL Workbench)
   Datos:   Encuesta en los Centros de Atención Turística (CAT), Gobierno de la
            Ciudad de Buenos Aires. Licencia CC BY 2.5 AR.
   Alcance: muestra de la encuesta CAT 2017 (1.999 registros de visitas y 4.044
            pasajeros). Es el módulo 1 del proyecto, para practicar modelado y
            consultas. Las conclusiones generales salen de la base completa
            (ver README).

   Objetivo
   Consultar, relacionar y analizar los Puntos CAT, su localización y las visitas
   registradas, incorporando de forma progresiva:
   SELECT > WHERE > ORDER BY > GROUP BY > funciones de agregación > JOIN
   > HAVING > CASE

   Modelo relacional (5 tablas)
     visitas.id_cat     -> cat.id_cat
     visitas.id_pais    -> paises.id_pais
     visitas.id_comuna  -> comunas.id_comuna
     cat.id_barrio      -> barrios.id_barrio
     barrios.id_comuna  -> comunas.id_comuna
   La tabla visitas también contiene la columna pasajeros.
   Los JOIN de las partes 3 y 4 son INNER JOIN: dejan afuera las visitas con
   clave nula. La Parte 6 verifica cuántas hay.

   Contenido
     Parte 1 · Análisis descriptivo
     Parte 2 · Totales y funciones de agregación
     Parte 3 · Frecuencias por país y por Punto CAT
     Parte 4 · Modelo relacional: JOIN, GROUP BY y HAVING
     Parte 5 · Clasificación con CASE
     Parte 6 · Controles de integridad
   ============================================================================= */


/* =============================================================================
   PARTE 1 · ANÁLISIS DESCRIPTIVO
   ============================================================================= */

-- 1.1 Listar todos los Puntos CAT registrados en la base.
SELECT * FROM cat;

-- 1.2 Mostrar solamente el id y el nombre de cada Punto CAT.
SELECT id_cat, cat
FROM cat;

-- 1.3 Mostrar todos los barrios registrados.
SELECT * FROM barrios;

-- 1.4 Mostrar los países registrados en la base.
SELECT * FROM paises;

-- 1.5 Mostrar los países que aparecen en las visitas (DISTINCT evita ids repetidos).
SELECT DISTINCT id_pais
FROM visitas;

-- 1.6 Lo mismo que 1.5, pero con el nombre del país en lugar del id.
SELECT DISTINCT v.id_pais, p.pais
FROM visitas v
JOIN paises p ON v.id_pais = p.id_pais
ORDER BY v.id_pais;

-- 1.7 Listar los Puntos CAT en orden alfabético.
SELECT *
FROM cat
ORDER BY cat ASC;

-- 1.8 Listar los Puntos CAT en orden alfabético inverso.
SELECT *
FROM cat
ORDER BY cat DESC;

-- 1.9 Mostrar los Puntos CAT cuyo nombre comienza con la letra "A".
SELECT *
FROM cat
WHERE cat LIKE 'A%';

-- 1.10 Mostrar solo las primeras 10 visitas (registros).
SELECT *
FROM visitas
LIMIT 10;

-- 1.11 Mostrar los 5 primeros Puntos CAT ordenados alfabéticamente.
SELECT *
FROM cat
ORDER BY cat ASC
LIMIT 5;


/* =============================================================================
   PARTE 2 · TOTALES Y FUNCIONES DE AGREGACIÓN
   COUNT · SUM · AVG · MIN · MAX
   ============================================================================= */

-- 2.1 Cantidad total de Puntos CAT.
SELECT COUNT(*) AS cantidad_centros
FROM cat;

-- 2.2 Cantidad de barrios.
SELECT COUNT(*) AS cantidad_barrios
FROM barrios;

-- 2.3 Cantidad de países registrados.
SELECT COUNT(*) AS cantidad_paises
FROM paises;

-- 2.4 Cantidad total de registros de visitas.
SELECT COUNT(*) AS cantidad_visitas
FROM visitas;

-- 2.5 Cantidad total de pasajeros de esas visitas.
SELECT SUM(pasajeros) AS total_pasajeros
FROM visitas;

-- 2.6 ¿"Cantidad de visitas" y "cantidad de pasajeros" representan lo mismo?
-- Respuesta: no. Una visita es una consulta realizada en un Punto CAT; los
-- pasajeros son las personas que acompañaban al turista en esa consulta. Por eso
-- el total de pasajeros es mayor que el total de visitas.

-- 2.7 Cantidad mínima, máxima y promedio de pasajeros por visita.
SELECT MIN(pasajeros) AS minimo,
       MAX(pasajeros) AS maximo,
       AVG(pasajeros) AS promedio
FROM visitas;


/* =============================================================================
   PARTE 3 · FRECUENCIAS POR PAÍS Y POR PUNTO CAT
   ============================================================================= */

-- 3.1 ¿Cuántos registros (visitas) tiene cada país?
-- Resultado de referencia en esta muestra: Argentina 747 visitas, Brasil 390.
SELECT p.pais, COUNT(*) AS cantidad_visitas
FROM visitas v
JOIN paises p ON v.id_pais = p.id_pais
GROUP BY p.pais
ORDER BY cantidad_visitas DESC;

-- 3.2 ¿Cuántos pasajeros corresponden a cada país?
SELECT p.pais, SUM(v.pasajeros) AS total_pasajeros
FROM visitas v
JOIN paises p ON v.id_pais = p.id_pais
GROUP BY p.pais
ORDER BY total_pasajeros DESC;

-- 3.3 Promedio de pasajeros por visita, por país.
SELECT p.pais, AVG(v.pasajeros) AS promedio_pasajeros
FROM visitas v
JOIN paises p ON v.id_pais = p.id_pais
GROUP BY p.pais
ORDER BY promedio_pasajeros DESC;

-- 3.4 Visitas en cada Punto CAT.
-- Resultado de referencia en esta muestra: Florida 975 visitas.
SELECT c.cat, COUNT(*) AS total_visitas
FROM visitas v
JOIN cat c ON v.id_cat = c.id_cat
GROUP BY c.cat
ORDER BY total_visitas DESC;

-- 3.5 Pasajeros en cada Punto CAT.
SELECT c.cat, SUM(v.pasajeros) AS total_pasajeros
FROM visitas v
JOIN cat c ON v.id_cat = c.id_cat
GROUP BY c.cat
ORDER BY total_pasajeros DESC;

-- 3.6 ¿Qué Punto CAT recibió más pasajeros?
-- Resultado de referencia en esta muestra: Florida, con 1.812 pasajeros.
SELECT c.cat, SUM(v.pasajeros) AS total_pasajeros
FROM visitas v
JOIN cat c ON v.id_cat = c.id_cat
GROUP BY c.cat
ORDER BY total_pasajeros DESC
LIMIT 1;


/* =============================================================================
   PARTE 4 · MODELO RELACIONAL: JOIN, GROUP BY Y HAVING
   ============================================================================= */

-- 4.1 Cada Punto CAT con el barrio donde se encuentra.
SELECT c.cat, b.barrio
FROM cat c
JOIN barrios b ON c.id_barrio = b.id_barrio
ORDER BY c.cat ASC;

-- 4.2 Cada Punto CAT con su barrio y su comuna.
SELECT c.cat, b.barrio, co.comuna
FROM cat c
JOIN barrios b  ON c.id_barrio = b.id_barrio
JOIN comunas co ON b.id_comuna = co.id_comuna
ORDER BY c.cat ASC;

-- 4.3 ¿Cuántos Puntos CAT hay por comuna?
SELECT co.comuna, COUNT(*) AS cat_por_comuna
FROM cat c
JOIN barrios b  ON c.id_barrio = b.id_barrio
JOIN comunas co ON b.id_comuna = co.id_comuna
GROUP BY co.comuna
ORDER BY cat_por_comuna DESC;

-- 4.4 ¿Cuántas visitas recibió cada comuna?
SELECT co.comuna, COUNT(*) AS cantidad_visitas
FROM visitas v
JOIN comunas co ON v.id_comuna = co.id_comuna
GROUP BY co.comuna
ORDER BY cantidad_visitas DESC;

-- 4.5 ¿Cuántos pasajeros corresponden a cada comuna?
SELECT co.comuna, SUM(v.pasajeros) AS cantidad_pasajeros
FROM visitas v
JOIN comunas co ON v.id_comuna = co.id_comuna
GROUP BY co.comuna
ORDER BY cantidad_pasajeros DESC;

-- 4.6 ¿De qué países provienen los pasajeros de cada comuna?
SELECT co.comuna, p.pais, SUM(v.pasajeros) AS cant_pasajeros
FROM visitas v
JOIN comunas co ON v.id_comuna = co.id_comuna
JOIN paises p   ON v.id_pais = p.id_pais
GROUP BY co.comuna, p.pais
ORDER BY co.comuna, cant_pasajeros DESC;

-- 4.7 Visitas por cada combinación de país y Punto CAT.
SELECT p.pais, c.cat, COUNT(*) AS cant_visitas
FROM visitas v
JOIN paises p ON v.id_pais = p.id_pais
JOIN cat c    ON v.id_cat = c.id_cat
GROUP BY p.pais, c.cat
ORDER BY cant_visitas DESC;

-- 4.8 Países que registran más de 100 visitas (HAVING filtra sobre el agregado).
SELECT p.pais, COUNT(*) AS cant_visitas
FROM visitas v
JOIN paises p ON v.id_pais = p.id_pais
GROUP BY p.pais
HAVING COUNT(*) > 100
ORDER BY cant_visitas DESC;


/* =============================================================================
   PARTE 5 · CLASIFICACIÓN CON CASE
   Nueva columna "categoria" según la cantidad de visitas de cada país:
     Baja  -> menos de 20 visitas
     Media -> entre 20 y 50 visitas (ambos extremos incluidos)
     Alta  -> más de 50 visitas
   ============================================================================= */

-- 5.1 Clasificar los países según su volumen de visitas.
SELECT p.pais,
       COUNT(*) AS cantidad_visitas,
       CASE
           WHEN COUNT(*) < 20              THEN 'Baja'
           WHEN COUNT(*) BETWEEN 20 AND 50 THEN 'Media'
           ELSE 'Alta'
       END AS categoria
FROM visitas v
JOIN paises p ON v.id_pais = p.id_pais
GROUP BY p.pais
ORDER BY cantidad_visitas DESC;


/* =============================================================================
   PARTE 6 · CONTROLES DE INTEGRIDAD
   Verifican que los JOIN de las partes 3 y 4 no hayan dejado datos afuera y que
   el modelo sea coherente consigo mismo.
   ============================================================================= */

-- 6.1 Visitas con alguna clave nula (esas filas no aparecen en los INNER JOIN).
SELECT COUNT(*)                AS total_visitas,
       SUM(id_cat IS NULL)     AS sin_cat,
       SUM(id_pais IS NULL)    AS sin_pais,
       SUM(id_comuna IS NULL)  AS sin_comuna
FROM visitas;

-- 6.2 Visitas cuya comuna registrada no coincide con la comuna del barrio de su
-- Punto CAT (la comuna se puede obtener por dos caminos; deberían coincidir).
SELECT COUNT(*) AS visitas_con_comuna_distinta
FROM visitas v
JOIN cat c     ON v.id_cat = c.id_cat
JOIN barrios b ON c.id_barrio = b.id_barrio
WHERE v.id_comuna <> b.id_comuna;

-- 6.3 Puntos CAT sin barrio asignado (no aparecerían en 4.1 a 4.3).
SELECT c.id_cat, c.cat
FROM cat c
LEFT JOIN barrios b ON c.id_barrio = b.id_barrio
WHERE b.id_barrio IS NULL;

-- 6.4 Los totales por país (3.1) y por Punto CAT (3.4) deben sumar el total de visitas.
SELECT (SELECT COUNT(*) FROM visitas)                                                   AS total_visitas,
       (SELECT COUNT(*) FROM visitas v JOIN paises p ON v.id_pais = p.id_pais)          AS visitas_con_pais,
       (SELECT COUNT(*) FROM visitas v JOIN cat c ON v.id_cat = c.id_cat)               AS visitas_con_cat;
