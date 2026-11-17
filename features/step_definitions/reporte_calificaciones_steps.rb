def crear_usuario_calificador(email, chat_id)
  post '/usuarios',
       { email: email, nombre: 'Calificador', chat_id: chat_id.to_s,
         username: "@#{email.split('@').first}" }.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

def registrar_calificaciones_multiples(email_prefix, _cod, caps, nota, cantidad)
  cantidad.times do |i|
    email = "#{email_prefix}_#{i}@test.com"
    chat_id = "chat_#{email_prefix}_#{i}"
    crear_usuario_calificador(email, chat_id)
    caps.each do |cap|
      registrar_visualizacion(email, cap)
      calificar(email, cap, nota)
    end
  end
end

def registrar_pelicula_con_calificaciones(fila)
  cod = fila['Código']
  post '/peliculas',
       { codigo: cod, titulo: fila['Título'], genero: fila['Género'],
         anio: fila['Año'].to_i }.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
  registrar_calificaciones_multiples("p_like_#{cod}", cod, [cod], 5, fila['Likes'].to_i)
  registrar_calificaciones_multiples("p_dislike_#{cod}", cod, [cod], 1, fila['Dislikes'].to_i)
end

def payload_capitulos_miniserie(cod, fila, caps)
  caps.each_with_index.map do |cap, idx|
    { codigo_miniserie: cod, titulo: fila['Título'], genero: fila['Género'],
      anio: fila['Año'].to_i, codigo_capitulo: cap, numero: idx + 1 }
  end
end

def registrar_miniserie_con_calificaciones(fila)
  cod = fila['Código']
  caps = ["CAP-#{cod}-1", "CAP-#{cod}-2"]
  post '/miniseries', payload_capitulos_miniserie(cod, fila, caps).to_json,
       { 'CONTENT_TYPE' => 'application/json' }
  registrar_calificaciones_multiples("ms_like_#{cod}", cod, caps, 5, fila['Likes'].to_i)
  registrar_calificaciones_multiples("ms_dislike_#{cod}", cod, caps, 1, fila['Dislikes'].to_i)
end

def payload_capitulos_serie(cod, fila, caps)
  caps.each_with_index.map do |cap, idx|
    { codigo_serie: cod, titulo: fila['Título'], genero: fila['Género'],
      anio: fila['Año'].to_i, codigo_capitulo: cap, numero: idx + 1, temporada: 1 }
  end
end

def registrar_serie_con_calificaciones(fila)
  cod = fila['Código']
  caps = (1..5).map { |n| "CAP-#{cod}-#{n}" }
  post '/series', payload_capitulos_serie(cod, fila, caps).to_json,
       { 'CONTENT_TYPE' => 'application/json' }
  registrar_calificaciones_multiples("s_like_#{cod}", cod, caps, 5, fila['Likes'].to_i)
  registrar_calificaciones_multiples("s_dislike_#{cod}", cod, caps, 1, fila['Dislikes'].to_i)
end

def registrar_contenido_segun_tipo(fila)
  case fila['Tipo'].to_s.downcase
  when 'película', 'pelicula'
    registrar_pelicula_con_calificaciones(fila)
  when 'miniserie'
    registrar_miniserie_con_calificaciones(fila)
  when 'serie'
    registrar_serie_con_calificaciones(fila)
  end
end

def verificar_datos_basicos(item, fila)
  expect(item).not_to be_nil
  esperado = { codigo: fila['Código'], titulo: fila['Título'],
               genero: fila['Género'], anio: fila['Año'].to_i }
  actual = item.slice(:codigo, :titulo, :genero).merge(anio: item[:anio].to_i)
  expect(actual).to eq(esperado)
end

def verificar_metricas_fila(item, fila)
  expect(item.slice(:likes, :dislikes)).to eq(
    likes: fila['Likes'].to_i,
    dislikes: fila['Dislikes'].to_i
  )
end

def verificar_fila_contenido(item, fila)
  verificar_datos_basicos(item, fila)
  verificar_metricas_fila(item, fila)
end

def pedir_reporte_calificaciones
  get '/reportes/calificaciones'
  @reporte = begin
    JSON.parse(last_response.body, symbolize_names: true)
  rescue StandardError
    {}
  end
end

Dado('que no existen contenidos en el catálogo') {}

Dado('que existen los siguientes contenidos:') do |tabla|
  tabla.hashes.each do |fila|
    registrar_contenido_segun_tipo(fila)
  end
end

Cuando('se pide el reporte de calificaciones') do
  pedir_reporte_calificaciones
end

Entonces('se obtiene vacío') do
  expect(last_response.status).to eq(200)
  total = (@reporte[:peliculas] || []) + (@reporte[:series] || []) + (@reporte[:miniseries] || [])
  expect(total).to be_empty
end

Entonces('se obtienen los siguientes contenidos:') do |tabla|
  expect(last_response.status).to eq(200)
  todos = (@reporte[:peliculas] || []) + (@reporte[:series] || []) + (@reporte[:miniseries] || [])
  tabla.hashes.each do |fila|
    item = todos.find { |c| c[:codigo] == fila['Código'] }
    verificar_fila_contenido(item, fila)
  end
end

Entonces('se obtienen las siguientes películas:') do |tabla|
  expect(last_response.status).to eq(200)
  peliculas = @reporte[:peliculas] || []
  expect(peliculas.size).to eq(tabla.hashes.size)
  tabla.hashes.each do |fila|
    item = peliculas.find { |c| c[:codigo] == fila['Código'] }
    verificar_fila_contenido(item, fila)
  end
end

Entonces('se obtienen las siguientes series:') do |tabla|
  expect(last_response.status).to eq(200)
  series = @reporte[:series] || []
  expect(series.size).to eq(tabla.hashes.size)
  tabla.hashes.each do |fila|
    item = series.find { |c| c[:codigo] == fila['Código'] }
    verificar_fila_contenido(item, fila)
  end
end

Entonces('se obtienen las siguientes miniseries:') do |tabla|
  expect(last_response.status).to eq(200)
  miniseries = @reporte[:miniseries] || []
  expect(miniseries.size).to eq(tabla.hashes.size)
  tabla.hashes.each do |fila|
    item = miniseries.find { |c| c[:codigo] == fila['Código'] }
    verificar_fila_contenido(item, fila)
  end
end
