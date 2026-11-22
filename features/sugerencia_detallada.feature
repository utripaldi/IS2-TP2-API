# language: es
Característica: Sugerencia detallada (US 3.3)
  Como usuario
  Quiero recibir una sugerencia detallada con información enriquecida y sinopsis
  Para conocer la trama, director y elenco de una obra antes de verla

  Reglas:
  - Devuelve un solo contenido aleatorio.
  - Enriquecido con sinopsis, director y actores provistos por OMDB, sumado a los datos locales (título, género, año).
  - Si el usuario ya visualizó el contenido, no se sugiere.

  Antecedentes:
    Dado que el algoritmo de sugerencias está fijado en "detallada"
    Y que existe el usuario registrado con mail "juan@test.com", nombre "Juan" y chat_id "1001"

  Escenario: SD1 - Sugerencia detallada exitosa para usuario registrado con datos en español
    Dado que existe la película con código "P1", título "El Secreto de sus Ojos", género "Policial" y año 2009
    Y que OMDB contiene los datos de "El Secreto de sus Ojos":
      | Director             | Actores                                              | Sinopsis                                                                      |
      | Juan José Campanella | Ricardo Darín, Soledad Villamil, Guillermo Francella | Un oficial de justicia retirado escribe una novela sobre un caso no resuelto. |
    Cuando el usuario "juan@test.com" solicita sugerencias
    Entonces se obtiene una sugerencia con un solo contenido
    Y la sugerencia contiene:
      | Título                 | Género   | Año  | Director             | Actores                                              | Sinopsis                                                                      |
      | El Secreto de sus Ojos | Policial | 2009 | Juan José Campanella | Ricardo Darín, Soledad Villamil, Guillermo Francella | Un oficial de justicia retirado escribe una novela sobre un caso no resuelto. |

  Escenario: SD2 - Contenido ya visualizado por el usuario no se sugiere
    Dado que existe la película "P1" titulada "Inception"
    Y existe la película "P2" titulada "Interstellar"
    Y que OMDB contiene los datos de "Interstellar":
      | Director          | Actores                            | Sinopsis                                                          |
      | Christopher Nolan | Matthew McConaughey, Anne Hathaway | Un grupo de científicos viaja al espacio para salvar a la humanidad. |
    Y el usuario "juan@test.com" ya visualizó "P1"
    Cuando el usuario "juan@test.com" solicita sugerencias
    Entonces la sugerencia es "Interstellar"

  Escenario: SD3 - No devuelve nada si todos los contenidos fueron visualizados
    Dado que existe la película "P1" titulada "Inception"
    Y el usuario "juan@test.com" ya visualizó "P1"
    Cuando el usuario "juan@test.com" solicita sugerencias
    Entonces no se devuelve ninguna sugerencia

  Escenario: SD4 - No devuelve nada si el catálogo está vacío
    Dado que no existen contenidos en el catálogo
    Cuando el usuario "juan@test.com" solicita sugerencias
    Entonces no se devuelve ninguna sugerencia

  Escenario: SD5 - Rechazar sugerencias para un usuario inexistente
    Dado que no existe ningún usuario con mail "inexistente@test.com"
    Cuando el usuario "inexistente@test.com" solicita sugerencias
    Entonces el sistema rechaza la solicitud de sugerencias indicando que el usuario no existe

  Escenario: SD6 - Miniserie con capítulos pendientes de ver se sigue recomendando
    Dado que existe la miniserie "MS1" con título "Chernobyl" y capítulos "CAP-MS1-1", "CAP-MS1-2" y "CAP-MS1-3"
    Y que OMDB contiene los datos de "Chernobyl":
      | Director    | Actores                                       | Sinopsis                                                      |
      | Johan Renck | Jared Harris, Stellan Skarsgård, Emily Watson | Los hombres y mujeres que se sacrificaron para salvar a Europa del desastre. |
    Y el usuario "juan@test.com" visualizó el contenido "CAP-MS1-1"
    Cuando el usuario "juan@test.com" solicita sugerencias
    Entonces la sugerencia es "Chernobyl"

  Escenario: SD7 - Serie con capítulos pendientes de ver se sigue recomendando
    Dado que existe la serie "S1" con título "Breaking Bad" y capítulos "CAP-S1-1" y "CAP-S1-2"
    Y que OMDB contiene los datos de "Breaking Bad":
      | Director       | Actores                      | Sinopsis                                                            |
      | Vince Gilligan | Bryan Cranston, Aaron Paul   | Un profesor de química con cáncer empieza a fabricar metanfetamina. |
    Y el usuario "juan@test.com" visualizó el contenido "CAP-S1-1"
    Cuando el usuario "juan@test.com" solicita sugerencias
    Entonces la sugerencia es "Breaking Bad"

  Escenario: SD8 - Miniserie con todos sus capítulos visualizados no se sugiere
    Dado que existe la miniserie "MS1" con título "Chernobyl" y capítulos "CAP-MS1-1" y "CAP-MS1-2"
    Y que existe la película con código "P1" y título "Inception"
    Y que OMDB contiene los datos de "Inception":
      | Director          | Actores                             | Sinopsis                              |
      | Christopher Nolan | Leonardo DiCaprio, Elliot Page     | Un ladrón que se infiltra en los sueños. |
    Y el usuario "juan@test.com" visualizó el contenido "CAP-MS1-1"
    Y el usuario "juan@test.com" visualizó el contenido "CAP-MS1-2"
    Cuando el usuario "juan@test.com" solicita sugerencias
    Entonces la sugerencia es "Inception"

  Escenario: SD9 - Serie con todos sus capítulos visualizados no se sugiere
    Dado que existe la serie "S1" con título "Breaking Bad" y capítulos "CAP-S1-1" y "CAP-S1-2"
    Y que existe la película con código "P1" y título "Inception"
    Y que OMDB contiene los datos de "Inception":
      | Director          | Actores                             | Sinopsis                              |
      | Christopher Nolan | Leonardo DiCaprio, Elliot Page     | Un ladrón que se infiltra en los sueños. |
    Y el usuario "juan@test.com" visualizó el contenido "CAP-S1-1"
    Y el usuario "juan@test.com" visualizó el contenido "CAP-S1-2"
    Cuando el usuario "juan@test.com" solicita sugerencias
    Entonces la sugerencia es "Inception"
  