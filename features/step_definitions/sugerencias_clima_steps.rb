def forzar_clima(situacion)
  post '/forzar-clima', { clima: situacion }.to_json
end

Dado(/(?:que )?el pronóstico indica "([^"]*)"/) do |situacion|
  forzar_clima(situacion)
end

Dado(
  'existe la miniserie {string} con título {string} y capítulos {string} y {string}'
) do |codigo, titulo, cap1, cap2|
  post '/miniseries',
       [
         { codigo_miniserie: codigo, titulo: titulo, genero: 'Drama', anio: 2019,
           codigo_capitulo: cap1, numero: 1 },
         { codigo_miniserie: codigo, titulo: titulo, genero: 'Drama', anio: 2019,
           codigo_capitulo: cap2, numero: 2 }
       ].to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Dado(
  'existe la serie {string} con título {string} y capítulos {string} y {string}'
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

Dado('existe la película con código {string} y título {string}') do |codigo, titulo|
  post '/peliculas',
       { codigo: codigo, titulo: titulo, genero: 'Ficción', anio: 2020 }.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Dado('existen {int} películas disponibles en el catálogo') do |cantidad|
  cantidad.times do |i|
    post '/peliculas',
         { codigo: "P_CLIMA_#{i}", titulo: "Película Clima #{i}",
           genero: 'Acción', anio: 2022 }.to_json,
         { 'CONTENT_TYPE' => 'application/json' }
  end
end

Dado('no existen series registradas en el catálogo') {}

Entonces('se le recomienda la película {string}') do |titulo|
  expect(last_response.status).to eq(200)
  expect(@sugerencias.any? { |s| s[:titulo] == titulo }).to be true
end

Entonces('se le recomienda la miniserie {string}') do |titulo|
  expect(last_response.status).to eq(200)
  expect(@sugerencias.any? { |s| s[:titulo] == titulo }).to be true
end

Entonces('se le recomienda la serie {string}') do |titulo|
  expect(last_response.status).to eq(200)
  expect(@sugerencias.any? { |s| s[:titulo] == titulo }).to be true
end

Entonces('la serie {string} no aparece entre las sugerencias') do |titulo|
  expect(@sugerencias.none? { |s| s[:titulo] == titulo }).to be true
end
