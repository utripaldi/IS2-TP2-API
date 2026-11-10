# language: es
@wip
Característica: Registro y notificación de visualizaciones
  Como dueño de la plataforma
  Quiero notificar la visualización de un contenido por parte de un usuario
  Para que el usuario tenga un seguimiento y pueda interactuar con el contenido

  Antecedentes:
    Dado que existe el usuario registrado con mail "carlos@test.com", nombre "Carlos" y chat_id "123456"

  Escenario: V1 - Registrar visualización de un capítulo de miniserie exitosamente
    Dado que existe la miniserie "MS1" con título "Stranger Things" y el capítulo con código "EP2" y número 2
    Cuando se registra la visualización de "EP2" para el usuario "carlos@test.com"
    Entonces el sistema confirma el registro de la visualización
    Y se guarda la fecha de visualización actual para "carlos@test.com" y "EP2"
    Y se envía un mensaje al usuario

  Escenario: V2 - Registrar visualización de una película exitosamente
    Dado que existe la película con código "P1" y título "Inception"
    Cuando se registra la visualización de "P1" para el usuario "carlos@test.com"
    Entonces el sistema confirma el registro de la visualización
    Y se guarda la fecha de visualización actual para "carlos@test.com" y "P1"
    Y se envía un mensaje al usuario

  Escenario: V3 - Registrar visualización de un capítulo de serie exitosamente
    Dado que existe la serie "S1" con título "Friends" y el capítulo con código "EP3" y número 3
    Cuando se registra la visualización de "EP3" para el usuario "carlos@test.com"
    Entonces el sistema confirma el registro de la visualización
    Y se guarda la fecha de visualización actual para "carlos@test.com" y "EP3"
    Y se envía un mensaje al usuario

  Escenario: V4 - Rechazar visualización de un usuario inexistente
    Dado que no existe ningún usuario con mail "inexistente@test.com"
    Y existe la película con código "P1"
    Cuando se intenta registrar la visualización de "P1" para el usuario "inexistente@test.com"
    Entonces el sistema rechaza la visualización indicando que el usuario no existe

  Escenario: V5 - Rechazar visualización de un contenido inexistente
    Dado que no existe ningún contenido con código "CODIGO_INEXISTENTE"
    Cuando se intenta registrar la visualización de "CODIGO_INEXISTENTE" para el usuario "carlos@test.com"
    Entonces el sistema rechaza la visualización indicando que el contenido no existe

  Escenario: V6 - Rechazar visualización con parámetros faltantes
    Cuando se intenta registrar una visualización con los siguientes datos:
      | Email           | Código Contenido |
      |                 | P1               |
      | carlos@test.com |                  |
    Entonces el sistema rechaza la visualización por datos inválidos
