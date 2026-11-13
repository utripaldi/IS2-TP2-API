# language: es
Característica: Novedades del catálogo

  Como usuario
  Quiero pedir las novedades
  Para estar al tanto del nuevo contenido

  @wip
  Escenario: N1 - Pedir las novedades con el catálogo vacío
    Dado que el catálogo no contiene contenidos
    Cuando se piden las novedades
    Entonces se obtiene una lista vacía

  @wip
  Escenario: N2 - Pedir las novedades con menos de 5 contenidos en el catálogo
    Dado que se incorporan las siguientes películas en el catálogo en sus respectivas fechas:
      | Codigo | Título    | Fecha      |
      | P1     | Inception | 2026-01-01 |
      | P2     | Matrix    | 2026-02-01 |
    Cuando se piden las novedades
    Entonces se obtienen los siguientes contenidos, en ese orden:
      | Codigo | Título    |
      | P2     | Matrix    |
      | P1     | Inception |

  @wip
  Escenario: N3 - Pedir las novedades con más de 5 contenidos en el catálogo
    Dado que se incorporan las siguientes películas en el catálogo en sus respectivas fechas:
      | Codigo | Título    | Fecha      |
      | P1     | Inception | 2026-01-01 |
      | P2     | Matrix    | 2026-02-01 |
      | P3     | Titanic   | 2026-03-01 |
      | P4     | Coco      | 2026-04-01 |
      | P5     | Up        | 2026-05-01 |
      | P6     | Alien     | 2026-06-01 |
    Cuando se piden las novedades
    Entonces se obtienen los siguientes contenidos, en ese orden:
      | Codigo | Título  |
      | P6     | Alien   |
      | P5     | Up      |
      | P4     | Coco    |
      | P3     | Titanic |
      | P2     | Matrix  |

  @wip
  Escenario: N4 - Una serie con un capítulo nuevo aparece entre las novedades
    Dado que se incorpora la siguiente serie en el catálogo en su respectiva fecha:
      | Codigo | Título          | Fecha      |
      | S1     | Stranger Things | 2026-01-01 |
    Y que se incorporan las siguientes películas en el catálogo en sus respectivas fechas:
      | Codigo | Título    | Fecha      |
      | P1     | Inception | 2026-02-01 |
      | P2     | Matrix    | 2026-02-01 |
      | P3     | Titanic   | 2026-02-01 |
      | P4     | Coco      | 2026-02-01 |
      | P5     | Up        | 2026-02-01 |
      | P6     | Alien     | 2026-02-01 |
    Y que se registran los siguientes capítulos en el catálogo en sus respectivas fechas:
      | Codigo Serie | Codigo Capítulo | Fecha      |
      | S1           | EP2             | 2026-06-01 |
    Cuando se piden las novedades
    Entonces el contenido con codigo "S1" y titulo "Stranger Things" aparece entre las novedades

  @wip
  Escenario: N5 - Una miniserie con un capítulo nuevo aparece entre las novedades
    Dado que se incorpora la siguiente miniserie en el catálogo en su respectiva fecha:
      | Codigo | Título    | Fecha      |
      | MS1    | Chernobyl | 2026-01-01 |
    Y que se incorporan las siguientes películas en el catálogo en sus respectivas fechas:
      | Codigo | Título    | Fecha      |
      | P1     | Inception | 2026-02-01 |
      | P2     | Matrix    | 2026-02-01 |
      | P3     | Titanic   | 2026-02-01 |
      | P4     | Coco      | 2026-02-01 |
      | P5     | Up        | 2026-02-01 |
      | P6     | Alien     | 2026-02-01 |
    Y que se registran los siguientes capítulos en el catálogo en sus respectivas fechas:
      | Codigo Miniserie | Codigo Capítulo | Fecha      |
      | MS1              | EP2             | 2026-06-01 |
    Cuando se piden las novedades
    Entonces el contenido con codigo "MS1" y titulo "Chernobyl" aparece entre las novedades

  @wip
  Escenario: N6 - Una serie con varios capítulos nuevos aparece una sola vez
    Dado que se incorpora la siguiente serie en el catálogo en su respectiva fecha:
      | Codigo | Título          | Fecha      |
      | S1     | Stranger Things | 2026-01-01 |
    Y que se incorporan las siguientes películas en el catálogo en sus respectivas fechas:
      | Codigo | Título    | Fecha      |
      | P1     | Inception | 2026-02-01 |
      | P2     | Matrix    | 2026-02-01 |
      | P3     | Titanic   | 2026-02-01 |
      | P4     | Coco      | 2026-02-01 |
      | P5     | Up        | 2026-02-01 |
      | P6     | Alien     | 2026-02-01 |
    Y que se registran los siguientes capítulos en el catálogo en sus respectivas fechas:
      | Codigo Serie | Codigo Capítulo | Fecha      |
      | S1           | EP2             | 2026-06-01 |
      | S1           | EP3             | 2026-06-01 |
    Cuando se piden las novedades
    Entonces el contenido con codigo "S1" y titulo "Stranger Things" aparece entre las novedades una sola vez

  @wip
  Escenario: N7 - Una miniserie con varios capítulos nuevos aparece una sola vez
    Dado que se incorpora la siguiente miniserie en el catálogo en su respectiva fecha:
      | Codigo | Título    | Fecha      |
      | MS1    | Chernobyl | 2026-01-01 |
    Y que se incorporan las siguientes películas en el catálogo en sus respectivas fechas:
      | Codigo | Título    | Fecha      |
      | P1     | Inception | 2026-02-01 |
      | P2     | Matrix    | 2026-02-01 |
      | P3     | Titanic   | 2026-02-01 |
      | P4     | Coco      | 2026-02-01 |
      | P5     | Up        | 2026-02-01 |
      | P6     | Alien     | 2026-02-01 |
    Y que se registran los siguientes capítulos en el catálogo en sus respectivas fechas:
      | Codigo Miniserie | Codigo Capítulo | Fecha      |
      | MS1              | EP2             | 2026-06-01 |
      | MS1              | EP3             | 2026-06-01 |
    Cuando se piden las novedades
    Entonces el contenido con codigo "MS1" y titulo "Chernobyl" aparece entre las novedades una sola vez

  @wip
  Escenario: N8 - Una serie sin capítulos nuevos no aparece entre las novedades
    Dado que se incorpora la siguiente serie en el catálogo en su respectiva fecha, sin capítulos nuevos:
      | Codigo | Título          | Fecha      |
      | S1     | Stranger Things | 2026-01-01 |
    Y que se incorporan las siguientes películas en el catálogo en sus respectivas fechas:
      | Codigo | Título    | Fecha      |
      | P1     | Inception | 2026-02-01 |
      | P2     | Matrix    | 2026-03-01 |
      | P3     | Titanic   | 2026-04-01 |
      | P4     | Coco      | 2026-05-01 |
      | P5     | Up        | 2026-06-01 |
    Cuando se piden las novedades
    Entonces el contenido con codigo "S1" y titulo "Stranger Things" no aparece entre las novedades
    Y se obtienen los siguientes contenidos, en ese orden:
      | Codigo | Título    |
      | P5     | Up        |
      | P4     | Coco      |
      | P3     | Titanic   |
      | P2     | Matrix    |
      | P1     | Inception |

  @wip
  Escenario: N9 - Una miniserie sin capítulos nuevos no aparece entre las novedades
    Dado que se incorpora la siguiente miniserie en el catálogo en su respectiva fecha, sin capítulos nuevos:
      | Codigo | Título    | Fecha      |
      | MS1    | Chernobyl | 2026-01-01 |
    Y que se incorporan las siguientes películas en el catálogo en sus respectivas fechas:
      | Codigo | Título    | Fecha      |
      | P1     | Inception | 2026-02-01 |
      | P2     | Matrix    | 2026-03-01 |
      | P3     | Titanic   | 2026-04-01 |
      | P4     | Coco      | 2026-05-01 |
      | P5     | Up        | 2026-06-01 |
    Cuando se piden las novedades
    Entonces el contenido con codigo "MS1" y titulo "Chernobyl" no aparece entre las novedades
    Y se obtienen los siguientes contenidos, en ese orden:
      | Codigo | Título    |
      | P5     | Up        |
      | P4     | Coco      |
      | P3     | Titanic   |
      | P2     | Matrix    |
      | P1     | Inception |
