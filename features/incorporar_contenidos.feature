# language: es
Característica: Gestión del catálogo de contenidos

  Como dueño de la plataforma
  Quiero agregar contenidos
  Para mantener actualizado el catálogo

  Regla: Incorporar películas
    Escenario: P1 - Incorporar exitosamente una película nueva al catálogo
      Dado que la película con codigo "P1" no existe en el catálogo
      Cuando se ingresa la película con los siguientes datos:
        | Codigo | Título    | Género  | Año  |
        | P1     | Inception | Ficción | 2010 |
      Entonces la película "P1" se guarda exitosamente en el catálogo

    Escenario: P2 - Rechazar la incorporación de una película duplicada
      Dado que ya existe en el catálogo la película con el codigo "P1"
      Cuando se intenta agregar una película con el codigo "P1"
      Entonces el sistema rechaza la incorporación

    Escenario: P3 - Rechazar la incorporación de una película con datos incompletos
      Dado que se desea agregar una película al catálogo
      Cuando se ingresa la película con los siguientes datos:
        | Codigo   | Título      | Género    | Año    |
        | <Codigo> | <Título>    | <Género>  | <Año>  |
      Entonces el sistema rechaza la incorporación

      Ejemplos:
        | Codigo | Título    | Género  | Año  |
        |        | Inception | Ficción | 2016 |
        | P1     |           | Ficción | 2016 |
        | P1     | Inception |         | 2016 |
        | P1     | Inception | Ficción |      |

    Escenario: P4 - Carga múltiple de películas en el catálogo
      Dado que el catálogo no contiene los codigos "P1" ni "P2"
      Cuando se incorporan las siguientes películas:
        | Codigo | Título  | Género  | Año  |
        | P1     | Matrix  | Ficción | 1999 |
        | P2     | Titanic | Drama   | 1997 |
      Entonces la película "P1" se guarda exitosamente en el catálogo
      Y la película "P2" se guarda exitosamente en el catálogo
    
    Escenario: P5 - Carga múltiple con una pelicula existente
      Dado que el catálogo contiene la película con codigo "P1"
      Cuando se incorporan las siguientes películas:
        | Codigo | Título  | Género  | Año  |
        | P1     | Matrix  | Ficción | 1999 |
        | P2     | Titanic | Drama   | 1997 |
      Entonces el sistema solo guarda la película "P2" en el catálogo exitosamente

  Regla: Incorporar miniserie
    Escenario: MS1 - Incorporar un capítulo de una miniserie inexistente
      Dado que la miniserie con codigo "MS1" no existe en el catálogo
      Cuando se registra un capítulo con los siguientes datos:
        | Codigo Miniserie | Codigo Capítulo | Número | Título Miniserie | Género | Año  |
        | MS1              | EP1             | 1      | Chernobyl        | Drama  | 2019 |
      Entonces se crea el capítulo "1" con codigo "EP1" para la miniserie con codigo "MS1", titulo "Chernobyl", genero "Drama" y año "2019"

    Escenario: MS2 - Incorporar un capítulo a una miniserie ya existente
      Dado que existe la miniserie "MS1" registrada en el catálogo
      Y el capítulo "EP2" no está registrado
      Cuando se ingresa el capítulo "2" con codigo "EP2" para la miniserie "MS1"
      Entonces se crea el capítulo "2" con codigo "EP2" para la miniserie con codigo "MS1"

    Escenario: MS3 - Rechazar un capítulo con codigo duplicado dentro de una misma miniserie
      Dado que ya existe el capítulo con codigo "EP1" en la miniserie "MS1"
      Cuando se intenta registrar un capítulo con el codigo "EP1" en la miniserie "MS1"
      Entonces el sistema rechaza la incorporación del capitulo de la miniserie

    Escenario: MS4 - Rechazar un capítulo con codigo duplicado
      Dado que ya existe el capítulo con codigo "EP1"
      Cuando se intenta registrar un capítulo con el codigo "EP1"
      Entonces el sistema rechaza la incorporación del capitulo de la miniserie

    Escenario: MS5 - Incorporar capítulos de varias miniseries
      Dado que no existen los codigos de miniserie "MS1" y "MS2"
      Cuando se registra varios capítulos y varias miniseries con los siguientes datos:
        | Codigo Miniserie | Codigo Capítulo | Número | Título Miniserie | Género | Año  |
        | MS1              | EP1             | 1      | Chernobyl        | Drama  | 2019 |
        | MS1              | EP2             | 2      | Chernobyl        |        |      |
        | MS2              | EP3             | 1      | Dark             | Drama  | 2019 |
        | MS2              | EP4             | 2      | Dark             |        |      |
      Entonces el sistema crea la miniserie "MS1" con "2" capítulos
      Y el sistema crea la miniserie "MS2" con "2" capítulos

    Escenario: MS6 - Incorporar un capítulo de una miniserie inexistente con falta de parámetros de miniserie
      Dado que la miniserie con codigo "MS1" no existe en el catálogo
      Cuando se registra un capítulo con los siguientes datos:
        | Codigo Miniserie | Codigo Capítulo | Número |
        | MS1              | EP1             | 1      | 
      Entonces el sistema rechaza la incorporación del capitulo de la miniserie
    
    Escenario: MS7 - Incorporar un capítulo de una miniserie con datos faltantes
      Dado que la miniserie con codigo <Codigo Miniserie> no existe en el catálogo
      Cuando se registra un capítulo con los siguientes datos:
        | Codigo Miniserie   | Codigo Capítulo   | Número   | Título Miniserie   | Género   | Año    |
        | <Codigo Miniserie> | <Codigo Capítulo> | <Número> | <Título Miniserie> | <Género> | <Año>  |
      Entonces el sistema rechaza la incorporación del capitulo de la miniserie

      Ejemplos:
        | Codigo Miniserie | Codigo Capítulo | Número | Título Miniserie | Género | Año  |
        |                  | EP1             | 1      | Chernobyl        | Drama  | 2019 |
        | MS1              |                 | 1      | Chernobyl        | Drama  | 2019 |
        | MS1              | EP1             |        | Chernobyl        | Drama  | 2019 |
        | MS1              | EP1             | 1      |                  | Drama  | 2019 |
        | MS1              | EP1             | 1      |Chernobyl         |        | 2019 |
        | MS1              | EP1             | 1      |Chernobyl         | Drama  |      |

    Escenario: MS8 - Incorporar capítulos de varias miniseries con algunas con algunas con campos faltantes
      Dado que no existen los codigos de miniserie "MS1" y "MS2"
      Cuando se registra varios capítulos y varias miniseries con los siguientes datos:
        | Codigo Miniserie | Codigo Capítulo | Número | Título Miniserie | Género | Año  |
        | MS1              | EP1             | 1      |                  | Drama  | 2019 |
        | MS2              | EP2             | 1      | Dark             | Drama  | 2019 |
        | MS2              | EP3             | 2      | Dark             |        |      |
      Entonces el sistema solo crea la miniserie "MS2" con "2" capítulos

    Escenario: MS9 - Rechazar un capítulo cuyo título no coincide con la miniserie existente
      Dado que existe la miniserie "MS1" registrada en el catálogo
      Y el capítulo "EP2" no está registrado
      Cuando se registra un capítulo con los siguientes datos:
        | Codigo Miniserie | Codigo Capítulo | Número | Título Miniserie |
        | MS1              | EP2             | 2      | Dark              |
      Entonces el sistema rechaza la incorporación del capitulo de la miniserie

  Regla: Incorporar series

    Escenario: S1 - Incorporar un capítulo a una serie inexistente
      Dado que la serie con codigo "S1" no existe en el catálogo 
      Cuando se registra un capítulo de serie con los siguientes datos:
        | Codigo Serie | Codigo Capítulo | Número | Temporada | Título Serie    | Género  | Año  |
        | S1           | EP1             | 1      | 1         | Stranger Things | Ficción | 2016 |
      Entonces se crea el capítulo "1" con codigo "EP1" asociado a la temporada "1" para la serie con codigo "S1", titulo "Stranger Things", genero "Ficción" y año "2016"

    Escenario: S2 - Incorporar un capítulo a una serie existente
      Dado que existe la serie "S1" en el catálogo
      Y el capítulo con codigo "EP2" no existe
      Cuando se registra un capítulo de serie con los siguientes datos:
        | Codigo Serie | Codigo Capítulo | Número | Temporada |
        | S1           | EP2             | 2      | 1         |
      Entonces se crea el capítulo "2" con codigo "EP2" asociado a la temporada "1" para la serie con codigo "S1"

    Escenario: S3 - Rechazar un capítulo con codigo duplicado
      Dado que ya existe el capítulo con codigo "EP1" en la serie "S1"
      Cuando se intenta registrar un capítulo de serie con el codigo "EP1"
      Entonces el sistema rechaza la incorporación del capitulo de la serie

    Escenario: S4 - Incorporar capítulos de varias series
      Dado que no existen las series "S1" y "S2"
      Cuando se registra varios capítulos y varias series con los siguientes datos:
        | Codigo Serie | Codigo Capítulo | Número | Temporada | Título Serie | Género | Año  |
        | S1           | EP1             | 1      | 1         | Chernobyl    | Drama  | 2019 |
        | S1           | EP2             | 2      | 1         | Chernobyl    |        |      |
        | S1           | EP3             | 1      | 2         | Chernobyl    |        |      |
        | S2           | EP4             | 1      | 1         | Dark         | Drama  | 2019 |
        | S2           | EP5             | 2      | 2         | Dark         |        |      |
      Entonces el sistema crea la serie "S1" con "3" capítulos
      Y el sistema crea la serie "S2" con "2" capítulos
    
    Escenario: S5 - Incorporar un capítulo de una serie inexistente con falta de parámetros de serie
      Dado que la serie con codigo "S1" no existe en el catálogo
      Cuando se registra un capítulo de serie con los siguientes datos:
        | Codigo Serie | Codigo Capítulo | Número | Temporada |
        | S1           | EP1             | 1      | 1         |
      Entonces el sistema rechaza la incorporación del capitulo de la serie

    Escenario: S6 - Incorporar un capítulo de una serie con datos faltantes
      Dado que la serie con codigo <Codigo Serie> no existe en el catálogo
      Cuando se registra un capítulo de serie con los siguientes datos:
        | Codigo Serie   | Codigo Capítulo   | Número   | Temporada  | Título Serie   | Género   | Año    |
        | <Codigo Serie> | <Codigo Capítulo> | <Número> | <Temporada>| <Título Serie> | <Género> | <Año>  |
      Entonces el sistema rechaza la incorporación del capitulo de la serie

      Ejemplos: 
        | Codigo Serie | Codigo Capítulo | Número | Temporada| Título Serie | Género | Año  |
        |              | EP1             | 1      | 1        | Chernobyl    | Drama  | 2019 |
        | S1           |                 | 1      | 1        | Chernobyl    | Drama  | 2019 |
        | S1           | EP1             |        | 1        | Chernobyl    | Drama  | 2019 |
        | S1           | EP1             | 1      |          | Chernobyl    | Drama  | 2019 |
        | S1           | EP1             | 1      | 1        |              | Drama  | 2019 |
        | S1           | EP1             | 1      | 1        | Chernobyl    |        | 2019 |
        | S1           | EP1             | 1      | 1        | Chernobyl    | Drama  |      | 

    Escenario: S7 - Incorporar capítulos de varias series con capítulos ya existentes
      Dado que existe la serie "S1" con los capítulos "EP1" y "EP2"
      Cuando se registra varios capítulos y varias series con los siguientes datos:
        | Codigo Serie | Codigo Capítulo | Número | Temporada | Título Serie    | Género | Año  |
        | S1           | EP1             | 1      | 1         | Stranger Things | Drama  | 2019 |
        | S1           | EP2             | 2      | 1         | Stranger Things |        |      |
        | S1           | EP3             | 1      | 2         | Stranger Things |        |      |
        | S2           | EP4             | 1      | 1         | Dark            | Drama  | 2019 |
        | S2           | EP5             | 2      | 2         | Dark            |        |      |
      Entonces se crea el capítulo "1" con codigo "EP3" asociado a la temporada "2" para la serie con codigo "S1"
      Y el sistema crea la serie "S2" con "2" capítulos

    Escenario: S8 - Rechazar un capítulo cuyo título no coincide con la serie existente
      Dado que existe la serie "S1" en el catálogo
      Y el capítulo con codigo "EP2" no existe
      Cuando se registra un capítulo de serie con los siguientes datos:
        | Codigo Serie | Codigo Capítulo | Número | Temporada | Título Serie |
        | S1           | EP2             | 2      | 1         | Breaking Bad |
      Entonces el sistema rechaza la incorporación del capitulo de la serie
