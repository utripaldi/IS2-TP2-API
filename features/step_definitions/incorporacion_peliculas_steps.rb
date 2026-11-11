PELICULA_EXISTENTE = {
  titulo: 'Matrix',
  genero: 'Ficción',
  anio: 1999
}.freeze

def datos_pelicula(fila)
  {
    codigo: fila['Codigo'],
    titulo: fila['Título'],
    genero: fila['Género'],
    anio: fila['Año']
  }
end

def crear_pelicula(datos)
  Pelicula.new(datos[:codigo], datos[:titulo], datos[:genero], datos[:anio])
end

def incorporar_peliculas(peliculas)
  post '/peliculas', peliculas.to_json, { 'CONTENT_TYPE' => 'application/json' }
  last_response.status
end

def buscar_pelicula(codigo)
  RepositorioPeliculas.new.buscar_por_codigo(codigo)
end

def guardar_pelicula(datos)
  RepositorioPeliculas.new.save(crear_pelicula(datos))
end

Dado('que la película con codigo {string} no existe en el catálogo') do |codigo|
  expect(buscar_pelicula(codigo)).to be_nil
end

Dado('que ya existe en el catálogo la película con el codigo {string}') do |codigo|
  guardar_pelicula(PELICULA_EXISTENTE.merge(codigo: codigo))
  @cantidad_peliculas_inicial = RepositorioPeliculas.new.all.size
end

Dado('que se desea agregar una película al catálogo') do
  @cantidad_peliculas_inicial = RepositorioPeliculas.new.all.size
end

Dado(
  'que el catálogo no contiene los codigos {string} ni {string}'
) do |primer_codigo, segundo_codigo|
  expect(buscar_pelicula(primer_codigo)).to be_nil
  expect(buscar_pelicula(segundo_codigo)).to be_nil
end

Dado('que el catálogo contiene la película con codigo {string}') do |codigo|
  guardar_pelicula(PELICULA_EXISTENTE.merge(codigo: codigo))
  @cantidad_peliculas_inicial = RepositorioPeliculas.new.all.size
end

Cuando('se ingresa la película con los siguientes datos:') do |tabla|
  peliculas = tabla.hashes.map { |fila| datos_pelicula(fila) }
  @status_incorporacion = incorporar_peliculas(peliculas)
end

Cuando('se intenta agregar una película con el codigo {string}') do |codigo|
  peliculas = PELICULA_EXISTENTE.merge(codigo: codigo)
  @status_incorporacion = incorporar_peliculas(peliculas)
end

Cuando('se incorporan las siguientes películas:') do |tabla|
  peliculas = tabla.hashes.map { |fila| datos_pelicula(fila) }
  @status_incorporacion = incorporar_peliculas(peliculas)
end

Entonces('la película {string} se guarda exitosamente en el catálogo') do |codigo|
  expect(@status_incorporacion).to eq(201)
  expect(buscar_pelicula(codigo)).not_to be_nil
end

Entonces('el sistema rechaza la incorporación') do
  expect(@status_incorporacion).to be_between(400, 499)
  expect(RepositorioPeliculas.new.all.size).to eq(@cantidad_peliculas_inicial)
end

Entonces('el sistema solo guarda la película {string} en el catálogo exitosamente') do |codigo|
  expect(@status_incorporacion).to be_between(200, 299)
  expect(buscar_pelicula(codigo)).not_to be_nil
  expect(RepositorioPeliculas.new.all.size).to eq(@cantidad_peliculas_inicial + 1)
end

Entonces('el sistema rechaza la incorporación del capitulo de la serie') do
  expect(@status_incorporacion).to be_between(400, 499)
end
