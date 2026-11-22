def agregar_a_lista(email, titulo)
  post '/lista', { email: email, titulo: titulo }.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

def servicio_listas_test
  Sinatra::Application.settings.servicio_listas
end

def verificar_respuesta_de_agregado
  expect(last_response.status).to eq(201)
  expect(JSON.parse(last_response.body)['agregado']).to be true
end

def verificar_contenido_en_lista(titulo, email)
  verificar_respuesta_de_agregado
  lista = servicio_listas_test.obtener_lista(email)
  expect(lista.contenidos.any? { |c| c.titulo == titulo }).to be true
end

Cuando('el usuario {string} agrega {string} a su lista') do |email, titulo|
  agregar_a_lista(email, titulo)
end

Cuando('el usuario {string} intenta agregar {string} a su lista') do |email, titulo|
  agregar_a_lista(email, titulo)
end

Dado(
  'que existe la serie {string} con título {string} y capítulos {string} y {string}'
) do |codigo, titulo, cap1, cap2|
  post '/series',
       [
         { codigo_serie: codigo, titulo: titulo, genero: 'Drama', anio: 2008,
           codigo_capitulo: cap1, numero: 1, temporada: 1 },
         { codigo_serie: codigo, titulo: titulo, genero: 'Drama', anio: 2008,
           codigo_capitulo: cap2, numero: 2, temporada: 1 }
       ].to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Dado('el usuario {string} tiene en su lista {string}') do |email, titulo|
  agregar_a_lista(email, titulo)
  expect(last_response.status).to eq(201)
end

Dado('que el usuario {string} tiene {int} contenidos en su lista') do |email, cantidad|
  repo_peliculas = RepositorioPeliculas.new
  cantidad.times do |i|
    codigo = "P_PREVIA_#{i + 1}"
    titulo = "Película Previa #{i + 1}"
    pelicula = repo_peliculas.buscar_por_codigo(codigo)
    unless pelicula
      pelicula = Pelicula.new(codigo, titulo, 'Ficción', 2000 + i)
      repo_peliculas.save(pelicula)
    end
    agregar_a_lista(email, titulo)
    expect(last_response.status).to eq(201)
  end
end

Dado('que no existe ningún contenido con título {string}') do |_titulo|
  # Asegurado por reset previo
end

Entonces('la película {string} aparece en la lista de {string}') do |titulo, email|
  verificar_contenido_en_lista(titulo, email)
end

Entonces('la serie {string} aparece en la lista de {string}') do |titulo, email|
  verificar_contenido_en_lista(titulo, email)
end

Entonces('la miniserie {string} aparece en la lista de {string}') do |titulo, email|
  verificar_contenido_en_lista(titulo, email)
end

Entonces('la película {string} no se duplica en la lista de {string}') do |titulo, email|
  expect(last_response.status).to eq(201)
  expect(JSON.parse(last_response.body)['agregado']).to be false
  lista = servicio_listas_test.obtener_lista(email)
  coincidencias = lista.contenidos.count { |c| c.titulo == titulo }
  expect(coincidencias).to eq(1)
end

Entonces('la lista de {string} contiene exactamente {int} contenidos') do |email, cantidad|
  lista = servicio_listas_test.obtener_lista(email)
  expect(lista.cantidad).to eq(cantidad)
end

Entonces('el sistema rechaza la solicitud') do
  expect(last_response.status).to be >= 400
end
