# language: es

Característica: Calificar contenidos

  Regla: La calificación debe ser un número entero entre 1 y 5

  Antecedentes:
    Dado que existe el usuario registrado con mail "carlos@test.com", nombre "Carlos" y chat_id "123456"

  Escenario: C1 - Calificar una película con un valor válido
    Dado que existe la película con código "P1"
    Y el usuario "carlos@test.com" visualizó el contenido "P1"
    Cuando el usuario "carlos@test.com" califica la película "P1" con 1
    Entonces el sistema confirma el registro de la calificación 1 para la película "P1"

  @wip
  Escenario: C2 - Calificar un capítulo de una serie con un valor válido
    Dado que existe la serie "S1" y el capítulo con código "EP1"
    Y el usuario "carlos@test.com" visualizó el contenido "EP1"
    Cuando el usuario "carlos@test.com" califica el capítulo "EP1" con 4
    Entonces el sistema confirma el registro de la calificación 4 para el capítulo "EP1"

  @wip
  Escenario: C3 - Calificar un capítulo de una miniserie con un valor válido
    Dado que existe la miniserie "MS1" y el capítulo con código "EP2"
    Y el usuario "carlos@test.com" visualizó el contenido "EP2"
    Cuando el usuario "carlos@test.com" califica el capítulo "EP2" con 3
    Entonces el sistema confirma el registro de la calificación 3 para el capítulo "EP2"

  @wip
  Escenario: C4 - Calificar distintos capítulos de una misma serie
    Dado que existe la serie "S1" y los capítulos con códigos "EP1" y "EP2"
    Y el usuario "carlos@test.com" visualizó el contenido "EP1"
    Y el usuario "carlos@test.com" visualizó el contenido "EP2"
    Cuando el usuario "carlos@test.com" califica el capítulo "EP1" con 4
    Y el usuario "carlos@test.com" califica el capítulo "EP2" con 5
    Entonces el sistema confirma el registro de la calificación 4 para el capítulo "EP1"
    Y el sistema confirma el registro de la calificación 5 para el capítulo "EP2"

  @wip
  Escenario: C5 - Calificar con un valor menor a 1
    Dado que existe la película con código "P1"
    Y el usuario "carlos@test.com" visualizó el contenido "P1"
    Cuando el usuario "carlos@test.com" intenta calificar la película "P1" con 0
    Entonces el sistema rechaza el registro

  @wip
  Escenario: C6 - Calificar con un valor mayor a 5
    Dado que existe la película con código "P1"
    Y el usuario "carlos@test.com" visualizó el contenido "P1"
    Cuando el usuario "carlos@test.com" intenta calificar la película "P1" con 6
    Entonces el sistema rechaza el registro

  Esquema del escenario: C7 - Calificación no entera
    Dado que existe la película con código "P1"
    Y el usuario "carlos@test.com" visualizó el contenido "P1"
    Cuando el usuario "carlos@test.com" intenta calificar la película "P1" con <calificación>
    Entonces el sistema rechaza el registro

    Ejemplos:
      | calificación |
      | "buena"      |
      | 3.5          |
      | 2.75         |
      | 2,75         |

  @wip
  Escenario: C8 - Segunda calificación del mismo contenido
    Dado que existe la película con código "P1"
    Y el usuario "carlos@test.com" visualizó el contenido "P1"
    Y el usuario "carlos@test.com" ya calificó la película "P1" con 4
    Cuando el usuario "carlos@test.com" intenta calificar la película "P1" con 5
    Entonces el sistema rechaza el registro

  @wip
  Escenario: C9 - Calificar un contenido no visualizado
    Dado que existe la película con código "P1"
    Y el usuario "carlos@test.com" no visualizó el contenido "P1"
    Cuando el usuario "carlos@test.com" intenta calificar la película "P1" con 4
    Entonces el sistema rechaza el registro

  @wip
  Escenario: C10 - Calificar un contenido inexistente
    Dado que no existe ningún contenido con código "S3"
    Cuando el usuario "carlos@test.com" intenta calificar el contenido "S3" con 4
    Entonces el sistema rechaza el registro

  @wip
  Escenario: C11 - Calificar sin indicar el valor
    Dado que existe la película con código "P1"
    Y el usuario "carlos@test.com" visualizó el contenido "P1"
    Cuando el usuario "carlos@test.com" intenta calificar la película "P1" sin indicar la calificación
    Entonces el sistema rechaza el registro