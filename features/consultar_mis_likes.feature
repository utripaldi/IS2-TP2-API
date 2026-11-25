# language: es

@wip
Característica: Consultar mis likes (US11)
  Como usuario
  Quiero ver mis contenidos likeados
  Para ver lo que me gustó y poder recomendarlo

  Reglas:
  - Solo los usuarios registrados pueden consultar sus likes.
  - Una película se considera likeada cuando el usuario la calificó con 4 o 5.
  - Una miniserie se considera likeada cuando el usuario calificó al menos 2 capítulos y el promedio es mayor o igual a 4.
  - Una serie se considera likeada cuando el usuario calificó al menos 5 capítulos y el promedio es mayor o igual a 4.
  - Las series y miniseries se presentan completas, no como capítulos individuales.

  Antecedentes:
    Dado que existe el usuario registrado con mail "juan@test.com", nombre "Juan" y chat_id "1001"

  Escenario: ML1 - Consultar likes cuando se tiene contenido likeado
    Dado que el usuario "juan@test.com" calificó los siguientes contenidos:
      | Tipo      | Título       | Género          | Año  | Calificaciones       |
      | Película  | Inception    | Ciencia Ficción | 2010 | 5                    |
      | Serie     | Breaking Bad | Crimen, Drama   | 2008 | 4, 4, 5, 5, 4       |
      | Miniserie | Chernobyl    | Drama, Historia | 2019 | 5, 4                 |
    Cuando el usuario "juan@test.com" consulta sus likes
    Entonces se presentan los siguientes contenidos likeados:
      | Tipo       | Título       | Género          | Año  |
      | Películas  | Inception    | Ciencia Ficción | 2010 |
      | Series     | Breaking Bad | Crimen, Drama   | 2008 |
      | Miniseries | Chernobyl    | Drama, Historia | 2019 |
    Y las series y miniseries se presentan sin listar sus capítulos

  Escenario: ML2 - Consultar likes cuando no se tiene contenido likeado
    Dado que el usuario "juan@test.com" calificó los siguientes contenidos:
      | Tipo      | Título          | Género          | Año  | Calificaciones |
      | Película  | Titanic         | Drama           | 1997 | 3              |
      | Serie     | The Last of Us   | Drama, Terror   | 2023 | 5, 5, 5, 5    |
      | Miniserie | Band of Brothers | Bélico, Drama   | 2001 | 5              |
    Cuando el usuario "juan@test.com" consulta sus likes
    Entonces se devuelve una colección de likes vacía

  Escenario: ML3 - Rechazar la consulta de likes para un usuario inexistente
    Dado que no existe ningún usuario con mail "inexistente@test.com"
    Cuando el usuario "inexistente@test.com" consulta sus likes
    Entonces el sistema rechaza la consulta de likes indicando que el usuario no existe
