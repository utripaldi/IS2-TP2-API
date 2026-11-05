# language: es
Característica: Gestión del catálogo de contenidos

  Como dueño de la plataforma
  Quiero agregar contenidos
  Para mantener actualizado el catálogo

  @wip
  Regla: Incorporar películas
    Escenario: P1 - Incorporar exitosamente una película nueva al catálogo
      Dado que la película con identificador "P1" no existe en el catálogo
      Cuando se ingresa la película con los siguientes datos:
        | Identificador | Título    | Género  | Año  |
        | P1            | Inception | Ficción | 2010 |
      Entonces la película "P1" se guarda exitosamente en el catálogo

    Escenario: P2 - Rechazar la incorporación de una película duplicada
      Dado que ya existe en el catálogo la película con el identificador "P1"
      Cuando se intenta agregar una película con el identificador "P1"
      Entonces el sistema rechaza la incorporación

    Escenario: P3 - Rechazar una película con un año anterior al mínimo permitido (1888)
      Dado que se desea agregar una película al catálogo
      Cuando se intenta registrar la película con el año "1850" y el identificador "P2"
      Entonces el sistema rechaza la incorporación

    Escenario: P4 - Rechazar la incorporación de una película con datos incompletos
      Dado que se desea agregar una película al catálogo
      Cuando se intenta registrar la película con el año "" y el identificador ""
      Entonces el sistema rechaza la incorporación

    Escenario: P5 - Carga múltiple de películas en el catálogo
      Dado que el catálogo no contiene los identificadores "P1" ni "P2"
      Cuando se incorporan las siguientes películas:
        | Identificador | Título  | Género  | Año  |
        | P1            | Matrix  | Ficción | 1999 |
        | P2            | Titanic | Drama   | 1997 |
      Entonces el sistema guarda ambas películas en el catálogo exitosamente

    Escenario: P6 - Rechazar una película con un año posterior al actual
      Dado que la fecha actual es "2026-01-01"
      Y se desea agregar una película al catálogo
      Cuando se intenta registrar la película con el año "2030" y el identificador "P2"
      Entonces el sistema rechaza la incorporación

  @wip
  Regla: Incorporar miniserie
    Escenario: MS1 - Incorporar un capítulo de una miniserie inexistente
      Dado que la miniserie "Chernobyl" con ID "MS1" no existe en el catálogo
      Cuando se registra un capítulo con los siguientes datos:
        | ID Miniserie | ID Capítulo | Número | Título Miniserie | Género | Año  |
        | MS1          | EP1         | 1      | Chernobyl        | Drama  | 2019 |
      Entonces el sistema crea la miniserie "MS1"
      Y guarda el capítulo "EP1" asociado a dicha miniserie

    Escenario: MS2 - Incorporar un capítulo a una miniserie ya existente
      Dado que existe la miniserie "MS1" registrada en el catálogo
      Y el capítulo "EP2" no está registrado
      Cuando se ingresa el capítulo "EP2" con número "2" para la miniserie "MS1"
      Entonces el sistema guarda el capítulo "EP2" en la miniserie "MS1"

    Escenario: MS3 - Rechazar un capítulo con ID duplicado
      Dado que ya existe el capítulo con identificador "EP1" en la miniserie "MS1"
      Cuando se intenta registrar un capítulo con el identificador "EP1"
      Entonces el sistema rechaza la incorporación

    Escenario: MS4 - Rechazar la incorporación de un capítulo con año inválido (1888)
      Dado que la fecha actual es "2026-01-01"
      Y se desea registrar un capítulo para la miniserie "MS1"
      Cuando se ingresa un capítulo con el año "1850" y el identificador "EP3"
      Entonces el sistema rechaza la incorporación

    Escenario: MS5 - Rechazar la incorporación de un capítulo con año posterior al actual
      Dado que la fecha actual es "2026-01-01"
      Y se desea registrar un capítulo para la miniserie "MS1"
      Cuando se ingresa un capítulo con el año "2030" y el identificador "EP3"
      Entonces el sistema rechaza la incorporación

    Escenario: MS6 - Incorporar capítulos de varias miniseries
      Dado que no existen los identificadores "MS1" y "MS2"
      Cuando se registra varios capítulos y varias miniseries con los siguientes datos:
        | ID Miniserie | ID Capítulo | Número | Título Miniserie | Género | Año  |
        | MS1          | EP1         | 1      | Chernobyl        | Drama  | 2019 |
        | MS1          | EP2         | 2      | Chernobyl        |        |      |
        | MS2          | EP1         | 1      | Dark             | Drama  | 2019 |
        | MS2          | EP2         | 2      | Dark             |        |      |
      Entonces el sistema crea la miniserie "MS1" y "MS2"

    Escenario: MS7 - Incorporar un capítulo de una miniserie inexistente con falta de parámetros de miniserie
      Dado que la miniserie "Chernobyl" con ID "MS1" no existe en el catálogo
      Cuando se registra un capítulo con los siguientes datos:
        | ID Miniserie | ID Capítulo | Número |
        | MS1          | EP1         | 1      | 
      Entonces el sistema rechaza la incorporación

  @wip
  Regla: Incorporar series
    Escenario: S1 - Incorporar un capítulo a una serie inexistente
      Dado que la serie "Stranger Things" con ID "S1" no existe en el catálogo 
      Cuando se registra un capítulo con los siguientes datos:
        | ID Serie | ID Capítulo | Número | Temporada | Título Serie    | Género  | Año  |
        | S1       | EP1         | 1      | 1         | Stranger Things | Ficción | 2016 |
      Entonces el sistema crea la serie "S1"
      Y guarda el capítulo "EP1" asociada a la Temporada 1 asociada a dicha serie

    Escenario: S2 - Incorporar un capítulo a una serie existente
      Dado que existe la serie "S1" en el catálogo
      Y el capítulo con ID "EP2" no existe
      Cuando se registra un capítulo con los siguientes datos:
        | ID Serie | ID Capítulo | Número | Temporada |
        | S1       | EP2         | 2      | 1         |
      Entonces el sistema guarda el capítulo "EP2" en la serie "S1"

    Escenario: S3 - Rechazar un capítulo con ID duplicado
      Dado que ya existe el capítulo con identificador "EP1" en la serie "S1"
      Cuando se intenta registrar un capítulo con el identificador "EP1"
      Entonces el sistema rechaza la incorporación

    Escenario: S4 - Rechazar la incorporación de un capítulo con año inválido (1888)
      Dado que la fecha actual es "2026-01-01"
      Y se desea registrar un capítulo para la serie "S1"
      Cuando se ingresa un capítulo con el año "1850" y el identificador "EP3"
      Entonces el sistema rechaza la incorporación

    Escenario: S5 - Rechazar la incorporación de un capítulo con año posterior al actual
      Dado que la fecha actual es "2026-01-01"
      Y se desea registrar un capítulo para la serie "S1"
      Cuando se ingresa un capítulo con el año "2030" y el identificador "EP3"
      Entonces el sistema rechaza la incorporación

    Escenario: S6 - Incorporar capítulos de varias series
      Dado que no existen los identificadores "S1" y "S2"
      Cuando se registra varios capítulos y varias series con los siguientes datos:
        | ID serie | ID Capítulo | Número | Temporada | Título serie | Género | Año  |
        | S1       | EP1         | 1      | 1         | Chernobyl    | Drama  | 2019 |
        | S1       | EP2         | 2      | 1         | Chernobyl    |        |      |
        | S1       | EP3         | 1      | 2         | Chernobyl    |        |      |
        | S2       | EP1         | 1      | 1         | Dark         | Drama  | 2019 |
        | S2       | EP2         | 2      | 2         | Dark         |        |      |
      Entonces el sistema crea la serie "S1" y "S2"

    Escenario: S7 - Incorporar un capítulo de una serie inexistente con falta de parámetros de serie
      Dado que la serie "Dark" con ID "S1" no existe en el catálogo
      Cuando se registra un capítulo con los siguientes datos:
        | ID Serie | ID Capítulo | Número |
        | S1       | EP1         | 1      | 
      Entonces el sistema rechaza la incorporación