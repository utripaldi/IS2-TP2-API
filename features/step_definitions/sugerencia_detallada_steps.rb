Dado(
  'que existe la película con código {string}, título {string}, género {string} y año {int}'
) do |codigo, titulo, genero, anio|
  post '/peliculas',
       { codigo: codigo, titulo: titulo, genero: genero, anio: anio }.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Dado('que OMDB contiene los datos de {string}:') do |titulo, tabla|
  datos = tabla.hashes.first
  servicio = Sinatra::Application.settings.servicio_sugerencias
  unless servicio.proveedor_omdb.is_a?(ProveedorOmdbMock)
    servicio.forzar_omdb(ProveedorOmdbMock.new)
  end
  servicio.proveedor_omdb.registrar(
    titulo,
    director: datos['Director'],
    actores: datos['Actores'],
    sinopsis: datos['Sinopsis']
  )
end

Entonces('se obtiene una sugerencia con un solo contenido') do
  expect(last_response.status).to eq(200)
  expect(@sugerencias.size).to eq(1)
end

Entonces('la sugerencia contiene:') do |tabla|
  expect(last_response.status).to eq(200)
  esperado = tabla.hashes.first
  sugerencia = @sugerencias.first

  expect(sugerencia[:titulo]).to eq(esperado['Título'])
  expect(sugerencia[:genero]).to eq(esperado['Género'])
  expect(sugerencia[:anio]).to eq(esperado['Año'].to_i)
  expect(sugerencia[:director]).to eq(esperado['Director'])
  expect(sugerencia[:actores]).to eq(esperado['Actores'])
  expect(sugerencia[:sinopsis]).to eq(esperado['Sinopsis'])
end

Dado(/(?:que )?existe la película "([^"]*)" titulada "([^"]*)"/) do |codigo, titulo|
  post '/peliculas',
       { codigo: codigo, titulo: titulo, genero: 'Ficción', anio: 2010 }.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Dado('el usuario {string} ya visualizó {string}') do |email, codigo|
  registrar_visualizacion(email, codigo)
end

Entonces('la sugerencia es {string}') do |titulo|
  expect(last_response.status).to eq(200)
  expect(@sugerencias.first[:titulo]).to eq(titulo)
end

Entonces('no se devuelve ninguna sugerencia') do
  expect(last_response.status).to eq(200)
  expect(@sugerencias).to be_empty
end
