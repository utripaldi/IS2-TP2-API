GRUPOS_LIKES = {
  'Películas' => :peliculas,
  'Series' => :series,
  'Miniseries' => :miniseries
}.freeze

def puntajes_likes(fila)
  fila['Calificaciones'].split(',').map { |puntaje| puntaje.strip.to_i }
end

def registrar_pelicula_likes(fila, indice)
  codigo = "LIKE-P#{indice + 1}"
  post '/peliculas',
       { codigo: codigo, titulo: fila['Título'], genero: fila['Género'],
         anio: fila['Año'].to_i }.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
  [codigo]
end

def payload_capitulos_likes(fila, codigo, puntajes, tipo)
  puntajes.each_index.map do |indice|
    payload = {
      titulo: fila['Título'], genero: fila['Género'], anio: fila['Año'].to_i,
      codigo_capitulo: "CAP-#{codigo}-#{indice + 1}", numero: indice + 1
    }
    if tipo == :serie
      payload.merge(codigo_serie: codigo,
                    temporada: 1)
    else
      payload.merge(codigo_miniserie: codigo)
    end
  end
end

def registrar_capitulos_likes(fila, indice, puntajes, tipo)
  prefijo = tipo == :serie ? 'S' : 'MS'
  codigo = "LIKE-#{prefijo}#{indice + 1}"
  payload = payload_capitulos_likes(fila, codigo, puntajes, tipo)
  post "/#{tipo == :serie ? 'series' : 'miniseries'}", payload.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
  payload.map { |capitulo| capitulo[:codigo_capitulo] }
end

def registrar_contenido_likes(fila, indice, puntajes)
  case fila['Tipo']
  when 'Película' then registrar_pelicula_likes(fila, indice)
  when 'Serie' then registrar_capitulos_likes(fila, indice, puntajes, :serie)
  when 'Miniserie' then registrar_capitulos_likes(fila, indice, puntajes, :miniserie)
  else raise "Tipo de contenido desconocido: #{fila['Tipo']}"
  end
end

def calificar_contenidos_likes(email, codigos, puntajes)
  codigos.zip(puntajes).each do |codigo, puntaje|
    registrar_visualizacion(email, codigo)
    calificar(email, codigo, puntaje)
  end
end

def grupos_likes_vacios
  { peliculas: [], series: [], miniseries: [] }
end

def contenido_like_desde(fila)
  { titulo: fila['Título'], genero: fila['Género'], anio: fila['Año'].to_i }
end

def agrupar_likes_esperados(tabla)
  tabla.hashes.each_with_object(grupos_likes_vacios) do |fila, grupos|
    grupos[GRUPOS_LIKES.fetch(fila['Tipo'])] << contenido_like_desde(fila)
  end
end

def parsear_respuesta_likes
  JSON.parse(last_response.body, symbolize_names: true)
rescue JSON::ParserError
  {}
end

Dado('que el usuario {string} calificó los siguientes contenidos:') do |email, tabla|
  tabla.hashes.each_with_index do |fila, indice|
    puntajes = puntajes_likes(fila)
    codigos = registrar_contenido_likes(fila, indice, puntajes)
    calificar_contenidos_likes(email, codigos, puntajes)
  end
end

Cuando('el usuario {string} consulta sus likes') do |email|
  get '/likes', { email: email }
  @respuesta_likes = parsear_respuesta_likes
end

Entonces('se presentan los siguientes contenidos likeados:') do |tabla|
  expect(last_response.status).to eq(200)
  expect(@respuesta_likes).to eq(agrupar_likes_esperados(tabla))
end

Entonces('las series y miniseries se presentan sin listar sus capítulos') do
  contenidos = @respuesta_likes[:series] + @respuesta_likes[:miniseries]
  tiene_capitulos = contenidos.any? do |contenido|
    contenido.key?(:capitulos) || contenido.key?(:codigo_capitulo)
  end
  expect(tiene_capitulos).to be false
end

Entonces('se devuelve una colección de likes vacía') do
  expect(last_response.status).to eq(200)
  expect(@respuesta_likes).to eq(grupos_likes_vacios)
end

Entonces('el sistema rechaza la consulta de likes indicando que el usuario no existe') do
  expect(last_response.status).to eq(404)
  expect(@respuesta_likes[:error]).to match(/usuario inexistente/i)
end
