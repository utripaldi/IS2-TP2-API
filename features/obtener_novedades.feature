# language: es
Característica: Novedades recomendadas del catálogo

  Como usuario
  Quiero pedir las novedades
  Para estar al tanto del nuevo contenido

  @wip
  Escenario: N1 - Pedir las novedades con el catálogo vacío
    Dado que el catálogo no contiene contenidos
    Cuando se piden las "5" novedades
    Entonces se obtiene una lista vacía

  @wip
  Escenario: N2 - Pedir las novedades con menos de 5 contenidos en el catálogo
    Dado que se cargaron las películas:
      | Código | Título    | Año  | Fecha y hora     |
      | P1     | Inception | 2010 | 2026-01-01 10:00 |
      | P2     | Matrix    | 1999 | 2026-01-02 13:00 |
      | P3     | Titanic   | 1997 | 2026-01-02 18:00 |
    Cuando se piden las "5" novedades
    Entonces se obtienen las siguientes novedades:
      | Orden | Código | Título    | Año  |
      | 1     | P3     | Titanic   | 1997 |
      | 2     | P2     | Matrix    | 1999 |
      | 3     | P1     | Inception | 2010 |

  @wip
  Escenario: N3 - Pedir las novedades con más de 5 contenidos en el catálogo
    Dado que se cargaron las películas:
      | Código | Título    | Año  | Fecha y hora     |
      | P1     | Inception | 2010 | 2026-01-01 10:00 |
      | P2     | Matrix    | 1999 | 2026-01-02 10:00 |
      | P3     | Titanic   | 1997 | 2026-01-03 10:00 |
      | P4     | Coco      | 2017 | 2026-01-04 10:00 |
      | P5     | Up        | 2009 | 2026-01-05 10:00 |
      | P6     | Alien     | 1979 | 2026-01-06 10:00 |
    Cuando se piden las "5" novedades
    Entonces se obtienen las siguientes novedades:
      | Orden | Código | Título  | Año  |
      | 1     | P6     | Alien   | 1979 |
      | 2     | P5     | Up      | 2009 |
      | 3     | P4     | Coco    | 2017 |
      | 4     | P3     | Titanic | 1997 |
      | 5     | P2     | Matrix  | 1999 |

  @wip
  Escenario: N4 - Una serie con un capítulo nuevo aparece entre las novedades
    Dado que se registró el capítulo de una serie:
      | Código serie | Código capítulo | Título serie    | Año  | Fecha y hora     |
      | S1           | EP1             | Stranger Things | 2016 | 2026-01-01 12:00 |
    Y se cargaron las películas:
      | Código | Título    | Año  | Fecha y hora     |
      | P1     | Inception | 2010 | 2026-02-01 09:00 |
      | P2     | Matrix    | 1999 | 2026-02-01 10:00 |
      | P3     | Titanic   | 1997 | 2026-02-01 11:00 |
      | P4     | Coco      | 2017 | 2026-02-01 12:00 |
      | P5     | Up        | 2009 | 2026-02-01 13:00 |
      | P6     | Alien     | 1979 | 2026-02-01 14:00 |
    Y se registró el capítulo de una serie:
      | Código serie | Código capítulo | Fecha y hora     |
      | S1           | EP2             | 2026-06-01 12:00 |
    Cuando se piden las "5" novedades
    Entonces se obtienen las siguientes novedades:
      | Orden | Código | Título          | Año  |
      | 1     | S1     | Stranger Things | 2016 |
      | 2     | P6     | Alien           | 1979 |
      | 3     | P5     | Up              | 2009 |
      | 4     | P4     | Coco            | 2017 |
      | 5     | P3     | Titanic         | 1997 |

  @wip
  Escenario: N5 - Una miniserie con un capítulo nuevo aparece entre las novedades
    Dado que se registró el capítulo de una miniserie:
      | Código miniserie | Código capítulo | Título miniserie | Año  | Fecha y hora     |
      | MS1              | EP1             | Chernobyl        | 2019 | 2026-01-01 12:00 |
    Y se cargaron las películas:
      | Código | Título    | Año  | Fecha y hora     |
      | P1     | Inception | 2010 | 2026-03-01 09:00 |
      | P2     | Matrix    | 1999 | 2026-03-01 10:00 |
      | P3     | Titanic   | 1997 | 2026-03-01 11:00 |
      | P4     | Coco      | 2017 | 2026-03-01 12:00 |
      | P5     | Up        | 2009 | 2026-03-01 13:00 |
      | P6     | Alien     | 1979 | 2026-03-01 14:00 |
    Y se registró el capítulo de una miniserie:
      | Código miniserie | Código capítulo | Fecha y hora     |
      | MS1              | EP2             | 2026-07-01 12:00 |
    Cuando se piden las "5" novedades
    Entonces se obtienen las siguientes novedades:
      | Orden | Código | Título    | Año  |
      | 1     | MS1    | Chernobyl | 2019 |
      | 2     | P6     | Alien     | 1979 |
      | 3     | P5     | Up        | 2009 |
      | 4     | P4     | Coco      | 2017 |
      | 5     | P3     | Titanic   | 1997 |

  @wip
  Escenario: N6 - Una serie con varios capítulos nuevos aparece una sola vez
    Dado que se registró el capítulo de una serie:
      | Código serie | Código capítulo | Título serie    | Año  | Fecha y hora     |
      | S1           | EP1             | Stranger Things | 2016 | 2026-01-01 12:00 |
    Y se cargaron las películas:
      | Código | Título    | Año  | Fecha y hora     |
      | P1     | Inception | 2010 | 2026-02-01 09:00 |
      | P2     | Matrix    | 1999 | 2026-02-01 10:00 |
      | P3     | Titanic   | 1997 | 2026-02-01 11:00 |
      | P4     | Coco      | 2017 | 2026-02-01 12:00 |
      | P5     | Up        | 2009 | 2026-02-01 13:00 |
      | P6     | Alien     | 1979 | 2026-02-01 14:00 |
    Y se registraron los capítulos de una serie:
      | Código serie | Código capítulo | Fecha y hora     |
      | S1           | EP2             | 2026-06-01 10:00 |
      | S1           | EP3             | 2026-06-02 15:00 |
    Cuando se piden las "5" novedades
    Entonces se obtienen las siguientes novedades:
      | Orden | Código | Título          | Año  |
      | 1     | S1     | Stranger Things | 2016 |
      | 2     | P6     | Alien           | 1979 |
      | 3     | P5     | Up              | 2009 |
      | 4     | P4     | Coco            | 2017 |
      | 5     | P3     | Titanic         | 1997 |

  @wip
  Escenario: N7 - Una miniserie con varios capítulos nuevos aparece una sola vez
    Dado que se registró el capítulo de una miniserie:
      | Código miniserie | Código capítulo | Título miniserie | Año  | Fecha y hora     |
      | MS1              | EP1             | Chernobyl        | 2019 | 2026-01-01 12:00 |
    Y se cargaron las películas:
      | Código | Título    | Año  | Fecha y hora     |
      | P1     | Inception | 2010 | 2026-03-01 09:00 |
      | P2     | Matrix    | 1999 | 2026-03-01 10:00 |
      | P3     | Titanic   | 1997 | 2026-03-01 11:00 |
      | P4     | Coco      | 2017 | 2026-03-01 12:00 |
      | P5     | Up        | 2009 | 2026-03-01 13:00 |
      | P6     | Alien     | 1979 | 2026-03-01 14:00 |
    Y se registraron los capítulos de una miniserie:
      | Código miniserie | Código capítulo | Fecha y hora     |
      | MS1              | EP2             | 2026-07-01 10:00 |
      | MS1              | EP3             | 2026-07-02 15:00 |
    Cuando se piden las "5" novedades
    Entonces se obtienen las siguientes novedades:
      | Orden | Código | Título    | Año  |
      | 1     | MS1    | Chernobyl | 2019 |
      | 2     | P6     | Alien     | 1979 |
      | 3     | P5     | Up        | 2009 |
      | 4     | P4     | Coco      | 2017 |
      | 5     | P3     | Titanic   | 1997 |

  @wip
  Escenario: N8 - Una serie con su último capítulo antiguo no aparece entre las novedades
    Dado que se registró el capítulo de una serie:
      | Código serie | Código capítulo | Título serie    | Año  | Fecha y hora     |
      | S1           | EP1             | Stranger Things | 2016 | 2026-01-01 12:00 |
    Y se cargaron las películas:
      | Código | Título    | Año  | Fecha y hora     |
      | P1     | Inception | 2010 | 2026-02-01 10:00 |
      | P2     | Matrix    | 1999 | 2026-03-01 10:00 |
      | P3     | Titanic   | 1997 | 2026-04-01 10:00 |
      | P4     | Coco      | 2017 | 2026-05-01 10:00 |
      | P5     | Up        | 2009 | 2026-06-01 10:00 |
    Cuando se piden las "5" novedades
    Entonces se obtienen las siguientes novedades:
      | Orden | Código | Título    | Año  |
      | 1     | P5     | Up        | 2009 |
      | 2     | P4     | Coco      | 2017 |
      | 3     | P3     | Titanic   | 1997 |
      | 4     | P2     | Matrix    | 1999 |
      | 5     | P1     | Inception | 2010 |

  @wip
  Escenario: N9 - Una miniserie con su último capítulo antiguo no aparece entre las novedades
    Dado que se registró el capítulo de una miniserie:
      | Código miniserie | Código capítulo | Título miniserie | Año  | Fecha y hora     |
      | MS1              | EP1             | Chernobyl        | 2019 | 2026-01-01 12:00 |
    Y se cargaron las películas:
      | Código | Título    | Año  | Fecha y hora     |
      | P1     | Inception | 2010 | 2026-02-01 10:00 |
      | P2     | Matrix    | 1999 | 2026-03-01 10:00 |
      | P3     | Titanic   | 1997 | 2026-04-01 10:00 |
      | P4     | Coco      | 2017 | 2026-05-01 10:00 |
      | P5     | Up        | 2009 | 2026-06-01 10:00 |
    Cuando se piden las "5" novedades
    Entonces se obtienen las siguientes novedades:
      | Orden | Código | Título    | Año  |
      | 1     | P5     | Up        | 2009 |
      | 2     | P4     | Coco      | 2017 |
      | 3     | P3     | Titanic   | 1997 |
      | 4     | P2     | Matrix    | 1999 |
      | 5     | P1     | Inception | 2010 |
