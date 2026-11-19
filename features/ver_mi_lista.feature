# language: es
@wip
Característica: Ver mi lista (US 5.2)
  Como usuario
  Quiero consultar los contenidos que tengo guardados en mi lista
  Para elegir qué mirar

  Reglas:
  - Devuelve la colección de contenidos guardados separados por tipo (películas, series, miniseries) y ordenados alfabéticamente por título.
  - De cada contenido se muestra título, género y año.

  Antecedentes:
    Dado que existe el usuario registrado con mail "juan@test.com", nombre "Juan" y chat_id "1001"

  Escenario: VL1 - Ver lista con contenidos separados por tipo y ordenados alfabéticamente
    Dado que existen los siguientes contenidos en el catálogo:
      | Tipo      | Título          | Género          | Año  |
      | Película  | Titanic         | Drama           | 1997 |
      | Película  | Avatar          | Ciencia Ficción | 2009 |
      | Serie     | Stranger Things | Terror          | 2016 |
      | Serie     | Breaking Bad    | Drama           | 2008 |
      | Miniserie | Chernobyl       | Drama           | 2019 |
      | Miniserie | Band of Brothers| Bélico          | 2001 |
    Y el usuario "juan@test.com" tiene en su lista "Titanic", "Avatar", "Stranger Things", "Breaking Bad", "Chernobyl" y "Band of Brothers"
    Cuando el usuario "juan@test.com" consulta su lista
    Entonces los contenidos de su lista se presentan asi:
      | Tipo       | Título           | Género          | Año  |
      | Películas  | Avatar           | Ciencia Ficción | 2009 |
      | Películas  | Titanic          | Drama           | 1997 |
      | Series     | Breaking Bad     | Drama           | 2008 |
      | Series     | Stranger Things  | Terror          | 2016 |
      | Miniseries | Band of Brothers | Bélico          | 2001 |
      | Miniseries | Chernobyl        | Drama           | 2019 |

  Escenario: VL2 - Usuario registrado con lista vacía devuelve lista vacía
    Dado que el usuario "juan@test.com" no tiene contenidos en su lista
    Cuando el usuario "juan@test.com" consulta su lista
    Entonces se devuelve una lista vacía

  Escenario: VL3 - Rechazar consulta de lista para un usuario inexistente
    Dado que no existe ningún usuario con mail "inexistente@test.com"
    Cuando el usuario "inexistente@test.com" consulta su lista
    Entonces el sistema rechaza la solicitud indicando que el usuario no existe