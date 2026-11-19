# language: es
@wip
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
