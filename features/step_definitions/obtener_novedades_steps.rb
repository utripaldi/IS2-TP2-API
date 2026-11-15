require 'time'

def establecer_fecha_incorporacion(contenido, fecha)
  tabla = contenido.is_a?(Pelicula) ? :peliculas : :capitulos

  filas_actualizadas = DB[tabla]
                       .where(id: contenido.id)
                       .update(created_on: fecha)

  raise "No se pudo actualizar la fecha de #{contenido.codigo}" unless filas_actualizadas == 1
end

def cargar_capitulos_serie(tabla)
  repositorio = RepositorioSeries.new
  tabla.hashes.each { |fila| cargar_capitulo_serie(fila, repositorio) }
end

def cargar_capitulo_serie(fila, repositorio)
  serie = buscar_o_crear_serie_novedad(fila, repositorio)
  capitulo = Capitulo.new(fila['Código capítulo'], siguiente_numero_serie(serie))

  serie.agregar_capitulo(capitulo, 1)
  repositorio.save(serie)
  fecha = Time.strptime(fila['Fecha y hora'], '%Y-%m-%d %H:%M')
  establecer_fecha_incorporacion(capitulo, fecha)
end

def buscar_o_crear_serie_novedad(fila, repositorio)
  codigo = fila['Código serie']
  repositorio.buscar_por_codigo(codigo) ||
    Serie.new(codigo, fila['Título serie'], 'Drama', fila['Año'].to_i)
end

def siguiente_numero_serie(serie)
  capitulos = serie.temporadas.values.flat_map { |temporada| temporada.capitulos.values }
  capitulos.map(&:numero).max.to_i + 1
end

def cargar_capitulos_miniserie(tabla)
  repositorio = RepositorioMiniseries.new
  tabla.hashes.each { |fila| cargar_capitulo_miniserie(fila, repositorio) }
end

def cargar_capitulo_miniserie(fila, repositorio)
  miniserie = buscar_o_crear_miniserie_novedad(fila, repositorio)
  capitulo = Capitulo.new(fila['Código capítulo'], siguiente_numero_miniserie(miniserie))

  miniserie.agregar_capitulo(capitulo)
  repositorio.save(miniserie)
  fecha = Time.strptime(fila['Fecha y hora'], '%Y-%m-%d %H:%M')
  establecer_fecha_incorporacion(capitulo, fecha)
end

def buscar_o_crear_miniserie_novedad(fila, repositorio)
  codigo = fila['Código miniserie']
  repositorio.buscar_por_codigo(codigo) ||
    Miniserie.new(codigo, fila['Título miniserie'], 'Drama', fila['Año'].to_i)
end

def siguiente_numero_miniserie(miniserie)
  miniserie.capitulos.values.map(&:numero).max.to_i + 1
end

Dado('que se cargaron las películas:') do |tabla|
  tabla.hashes.each do |fila|
    pelicula = Pelicula.new(
      fila['Código'],
      fila['Título'],
      'Drama',
      fila['Año'].to_i
    )

    RepositorioPeliculas.new.save(pelicula)

    fecha = Time.strptime(fila['Fecha y hora'], '%Y-%m-%d %H:%M')
    establecer_fecha_incorporacion(pelicula, fecha)
  end
end

Dado('que se registró el capítulo de una serie:') do |tabla|
  cargar_capitulos_serie(tabla)
end

Dado('que se registraron los capítulos de una serie:') do |tabla|
  cargar_capitulos_serie(tabla)
end

Dado('que se registró el capítulo de una miniserie:') do |tabla|
  cargar_capitulos_miniserie(tabla)
end

Dado('que se registraron los capítulos de una miniserie:') do |tabla|
  cargar_capitulos_miniserie(tabla)
end

Cuando('se piden las novedades') do
  get '/novedades'
end

Entonces('se obtiene una lista vacía') do
  expect(last_response.status).to eq(200)
  expect(JSON.parse(last_response.body)).to eq([])
end

Entonces('se obtienen las siguientes novedades:') do |tabla|
  expect(last_response.status).to eq(200)

  novedades = JSON.parse(last_response.body)

  obtenidas = novedades.map do |novedad|
    {
      'codigo' => novedad['codigo'],
      'titulo' => novedad['titulo'],
      'anio' => novedad['anio'].to_i
    }
  end

  esperadas = tabla.hashes.map do |fila|
    {
      'codigo' => fila['Código'],
      'titulo' => fila['Título'],
      'anio' => fila['Año'].to_i
    }
  end

  expect(obtenidas).to eq(esperadas)
end
