def solicitar_sugerencias(email)
  get "/sugerencias?email=#{email}"
  @sugerencias = begin
    JSON.parse(last_response.body, symbolize_names: true)
  rescue StandardError
    []
  end
end

def forzar_algoritmo_sugerencias(algoritmo)
  post '/forzar-sugerencias', { algoritmo: algoritmo }.to_json
end

Dado('que el algoritmo de sugerencias está fijado en {string}') do |algoritmo|
  forzar_algoritmo_sugerencias(algoritmo)
end

Dado(
  'que existe la miniserie {string} con título {string} y capítulos {string}, {string} y {string}'
) do |codigo, titulo, cap1, cap2, cap3|
  post '/miniseries',
       [
         { codigo_miniserie: codigo, titulo: titulo, genero: 'Drama', anio: 2019,
           codigo_capitulo: cap1, numero: 1 },
         { codigo_miniserie: codigo, titulo: titulo, genero: 'Drama', anio: 2019,
           codigo_capitulo: cap2, numero: 2 },
         { codigo_miniserie: codigo, titulo: titulo, genero: 'Drama', anio: 2019,
           codigo_capitulo: cap3, numero: 3 }
       ].to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Dado(
  'que existe la miniserie {string} con título {string} y capítulos {string} y {string}'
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

Dado('que existe la serie {string} con título {string} y los capítulos:') do |codigo, titulo, tabla|
  caps = tabla.hashes.map { |f| [f['Código'], f['Número'].to_i] }
  payload = caps.map do |cod_cap, num|
    { codigo_serie: codigo, titulo: titulo, genero: 'Drama', anio: 2008, codigo_capitulo: cod_cap,
      numero: num, temporada: 1 }
  end
  post '/series', payload.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

Dado(
  'el usuario {string} visualizó y calificó el contenido {string} con {int}'
) do |email, codigo, nota|
  registrar_visualizacion(email, codigo)
  calificar(email, codigo, nota)
end

Dado('el usuario {string} visualizó y calificó los capítulos:') do |email, tabla|
  tabla.hashes.each do |fila|
    cap = fila['Capítulo']
    nota = fila['Nota'].to_i
    registrar_visualizacion(email, cap)
    calificar(email, cap, nota)
  end
end

Dado(
  /(?:que )?existe la película con código "([^"]*)" y título "([^"]*)" con (\d+) likes/
) do |codigo, titulo, likes|
  post '/peliculas',
       { codigo: codigo, titulo: titulo, genero: 'Ficción', anio: 2020 }.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
  likes.to_i.times do |i|
    mail_liker = "liker_#{codigo}_#{i}@test.com"
    post '/usuarios',
         { email: mail_liker, nombre: "Liker #{i}", chat_id: "liker_chat_#{codigo}_#{i}",
           username: "@liker_#{codigo}_#{i}" }.to_json,
         { 'CONTENT_TYPE' => 'application/json' }
    registrar_visualizacion(mail_liker, codigo)
    calificar(mail_liker, codigo, 5)
  end
end

Dado(
  'que existen {int} películas likeadas disponibles que el usuario {string} no visualizó'
) do |cantidad, _email|
  cantidad.times do |i|
    codigo = "P_LIKE_#{i}"
    post '/peliculas',
         { codigo: codigo, titulo: "Película Like #{i}", genero: 'Acción', anio: 2022 }.to_json,
         { 'CONTENT_TYPE' => 'application/json' }
    mail_liker = "liker_p_#{i}@test.com"
    post '/usuarios',
         { email: mail_liker, nombre: "Liker P #{i}", chat_id: "liker_chat_p_#{i}",
           username: "@liker_p_#{i}" }.to_json,
         { 'CONTENT_TYPE' => 'application/json' }
    registrar_visualizacion(mail_liker, codigo)
    calificar(mail_liker, codigo, 5)
  end
end

Cuando('el usuario {string} solicita sugerencias') do |email|
  solicitar_sugerencias(email)
end

Entonces('se le recomienda la película {string} con {int} likes') do |titulo, likes|
  expect(last_response.status).to eq(200)
  contenido = @sugerencias.find { |s| s[:titulo] == titulo }
  expect(contenido).not_to be_nil
  expect(contenido[:likes]).to eq(likes)
end

Entonces('se le recomienda la miniserie {string} con {int} likes') do |titulo, likes|
  expect(last_response.status).to eq(200)
  contenido = @sugerencias.find { |s| s[:titulo] == titulo }
  expect(contenido).not_to be_nil
  expect(contenido[:likes]).to eq(likes)
end

Entonces('se le recomienda la serie {string} con {int} likes') do |titulo, likes|
  expect(last_response.status).to eq(200)
  contenido = @sugerencias.find { |s| s[:titulo] == titulo }
  expect(contenido).not_to be_nil
  expect(contenido[:likes]).to eq(likes)
end

Entonces('las sugerencias se presentan en el siguiente orden:') do |tabla|
  expect(last_response.status).to eq(200)
  esperados = tabla.hashes
  esperados.each_with_index do |fila, index|
    expect(@sugerencias[index][:titulo]).to eq(fila['Título'])
    expect(@sugerencias[index][:likes]).to eq(fila['Likes'].to_i)
  end
end

Entonces('la película {string} no aparece entre las sugerencias') do |titulo|
  expect(@sugerencias.none? { |s| s[:titulo] == titulo }).to be true
end

Entonces('la miniserie {string} no aparece entre las sugerencias') do |titulo|
  expect(@sugerencias.none? { |s| s[:titulo] == titulo }).to be true
end

Entonces('la miniserie {string} se sugiere una sola vez sin listar sus capítulos') do |titulo|
  coincidencias = @sugerencias.select { |s| s[:titulo] == titulo }
  expect(coincidencias.size).to eq(1)
  expect(coincidencias.first[:capitulos]).to be_nil
end

Entonces('se devuelven exactamente {int} sugerencias') do |cantidad|
  expect(last_response.status).to eq(200)
  expect(@sugerencias.size).to eq(cantidad)
end

Dado('que el catálogo no contiene contenidos') {}

Entonces('se devuelve una lista de sugerencias vacía') do
  expect(last_response.status).to eq(200)
  expect(@sugerencias).to be_empty
end

Entonces('el sistema rechaza la solicitud de sugerencias indicando que el usuario no existe') do
  expect(last_response.status).to eq(404)
end
