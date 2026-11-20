def forzar_fecha_hora(fecha)
  post '/forzar-fecha-hora', { fecha: fecha }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

def cargar_capitulos_serie(tabla)
  tabla.hashes.each { |fila| cargar_capitulo_serie(fila) }
end

def cargar_capitulo_serie(fila)
  forzar_fecha_hora(fila['Fecha y hora'])
  serie = RepositorioSeries.new.buscar_por_codigo(fila['Código serie'])
  payload = {
    codigo_serie: fila['Código serie'],
    codigo_capitulo: fila['Código capítulo'],
    numero: siguiente_numero_serie(serie),
    temporada: 1,
    titulo: fila['Título serie'],
    genero: 'Drama',
    anio: fila['Año']
  }.compact

  post '/series', payload.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

def siguiente_numero_serie(serie)
  return 1 if serie.nil?

  capitulos = serie.temporadas.values.flat_map { |temporada| temporada.capitulos.values }
  capitulos.map(&:numero).max.to_i + 1
end

def cargar_capitulos_miniserie(tabla)
  tabla.hashes.each { |fila| cargar_capitulo_miniserie(fila) }
end

def cargar_capitulo_miniserie(fila)
  forzar_fecha_hora(fila['Fecha y hora'])
  miniserie = RepositorioMiniseries.new.buscar_por_codigo(fila['Código miniserie'])
  payload = {
    codigo_miniserie: fila['Código miniserie'],
    codigo_capitulo: fila['Código capítulo'],
    numero: siguiente_numero_miniserie(miniserie),
    titulo: fila['Título miniserie'],
    genero: 'Drama',
    anio: fila['Año']
  }.compact

  post '/miniseries', payload.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

def siguiente_numero_miniserie(miniserie)
  return 1 if miniserie.nil?

  miniserie.capitulos.values.map(&:numero).max.to_i + 1
end

def cargar_peliculas(tabla)
  tabla.hashes.each { |fila| cargar_pelicula(fila) }
end

def cargar_pelicula(fila)
  forzar_fecha_hora(fila['Fecha y hora'])
  payload = {
    codigo: fila['Código'],
    titulo: fila['Título'],
    genero: 'Drama',
    anio: fila['Año']
  }

  post '/peliculas', payload.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Dado('que se cargaron las películas:') do |tabla|
  cargar_peliculas(tabla)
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
