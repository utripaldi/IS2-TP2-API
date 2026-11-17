# language: es
Característica: Reporte de calificaciones

  Como dueño 
  Quiero un reporte de calificaciones 
  Para tener métrica de valoración del contenido

  Reglas:
  - El reporte incluye todas las películas, series y miniseries del catálogo.
  - El reporte no incluye los capítulos de las series ni de las miniseries.
  - Los contenidos se agrupan por tipo: películas, series y miniseries.

  @wip
  Escenario: RC1 - Reporte con el catálogo vacío
    Dado que no existen contenidos en el catálogo
    Cuando se pide el reporte de calificaciones
    Entonces se obtiene vacío

  @wip
  Escenario: RC2 - Reporte con un contenido calificado
    Dado que existen los siguientes contenidos:
      | Código | Tipo     | Título    | Género          | Año  | Likes | Dislikes |
      | P1     | Película | Inception | Ciencia Ficción | 2010 | 3     | 2        |
    Cuando se pide el reporte de calificaciones
    Entonces se obtienen los siguientes contenidos:
      | Código | Tipo     | Título    | Género          | Año  | Likes | Dislikes |
      | P1     | Película | Inception | Ciencia Ficción | 2010 | 3     | 2        |

  @wip
  Escenario: RC3 - Reporte con varios contenidos, incluyendo uno sin calificaciones
    Dado que existen los siguientes contenidos:
      | Código | Tipo     | Título     | Género          | Año  | Likes | Dislikes |
      | P1     | Película | Inception  | Ciencia Ficción | 2010 | 3     | 2        |
      | P2     | Película | El Padrino | Drama           | 1972 | 0     | 0        |
    Cuando se pide el reporte de calificaciones
    Entonces se obtienen los siguientes contenidos:
      | Código | Tipo     | Título     | Género          | Año  | Likes | Dislikes |
      | P1     | Película | Inception  | Ciencia Ficción | 2010 | 3     | 2        |
      | P2     | Película | El Padrino | Drama           | 1972 | 0     | 0        |

  @wip
  Escenario: RC4 - Reporte con varios contenidos de todos los tipos mezclados, agrupados por tipo
    Dado que existen los siguientes contenidos:
      | Código | Tipo      | Título          | Género          | Año  | Likes | Dislikes |
      | S1     | Serie     | Stranger Things | Terror          | 2016 | 2     | 0        |
      | P1     | Película  | Inception       | Ciencia Ficción | 2010 | 3     | 1        |
      | MS1    | Miniserie | Chernobyl       | Drama           | 2019 | 0     | 2        |
      | P2     | Película  | El Padrino      | Drama           | 1972 | 5     | 0        |
      | MS2    | Miniserie | Cosmos          | Documental      | 2014 | 4     | 1        |
      | S2     | Serie     | Dark            | Ciencia Ficción | 2017 | 6     | 3        |
      | P3     | Película  | Parásitos       | Drama           | 2019 | 0     | 0        |
      | S3     | Serie     | Breaking Bad    | Drama           | 2008 | 8     | 2        |
      | MS3    | Miniserie | Gambito de Dama | Drama           | 2020 | 7     | 0        |
    Cuando se pide el reporte de calificaciones
    Entonces se obtienen las siguientes películas:
      | Código | Título     | Género          | Año  | Likes | Dislikes |
      | P1     | Inception  | Ciencia Ficción | 2010 | 3     | 1        |
      | P2     | El Padrino | Drama           | 1972 | 5     | 0        |
      | P3     | Parásitos  | Drama           | 2019 | 0     | 0        |
    Y se obtienen las siguientes series:
      | Código | Título          | Género          | Año  | Likes | Dislikes |
      | S1     | Stranger Things | Terror          | 2016 | 2     | 0        |
      | S2     | Dark            | Ciencia Ficción | 2017 | 6     | 3        |
      | S3     | Breaking Bad    | Drama           | 2008 | 8     | 2        |
    Y se obtienen las siguientes miniseries:
      | Código | Título          | Género     | Año  | Likes | Dislikes |
      | MS1    | Chernobyl       | Drama      | 2019 | 0     | 2        |
      | MS2    | Cosmos          | Documental | 2014 | 4     | 1        |
      | MS3    | Gambito de Dama | Drama      | 2020 | 7     | 0        |