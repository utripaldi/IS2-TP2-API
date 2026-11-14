# rubocop:disable Layout/LineLength

Before do
  @respuestas_calificaciones = []
end

def chat_id_de(email)
  usuario = RepositorioUsuarios.new.buscar_por_email(email)
  raise "Usuario no encontrado: #{email}" if usuario.nil?

  usuario.chat_id
end

def parsear_puntaje(raw)
  case raw
  when /^"([^"]*)"$/ then Regexp.last_match(1)
  when /^\d+\.\d+$/ then raw.to_f
  when /^\d+$/ then raw.to_i
  else raw
  end
end

def calificar(email, codigo, puntaje)
  post '/calificaciones',
       { chat_id: chat_id_de(email), codigo: codigo, puntaje: puntaje }.compact.to_json,
       { 'CONTENT_TYPE' => 'application/json' }

  @respuestas_calificaciones ||= []
  @respuestas_calificaciones << {
    codigo: codigo,
    puntaje: puntaje,
    status: last_response.status,
    body: JSON.parse(last_response.body)
  }
end

def calificacion_previa(email, codigo, puntaje)
  post '/calificaciones',
       { chat_id: chat_id_de(email), codigo: codigo, puntaje: puntaje }.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

def crear_pelicula_api(codigo)
  post '/peliculas',
       { codigo: codigo, titulo: codigo.to_s, genero: 'Ficción', anio: 2010 }.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

def crear_serie_api(codigo_serie, capitulos)
  payload = capitulos.map do |codigo_capitulo, numero|
    {
      codigo_serie: codigo_serie,
      titulo: codigo_serie.to_s,
      genero: 'Comedia',
      anio: 2000,
      codigo_capitulo: codigo_capitulo,
      numero: numero,
      temporada: 1
    }
  end
  post '/series', payload.to_json, { 'CONTENT_TYPE' => 'application/json' }
end

def crear_miniserie_api(codigo_miniserie, codigo_capitulo, numero)
  post '/miniseries',
       [{
         codigo_miniserie: codigo_miniserie,
         titulo: codigo_miniserie.to_s,
         genero: 'Drama',
         anio: 2019,
         codigo_capitulo: codigo_capitulo,
         numero: numero
       }].to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Dado('que existe la película con código {string}') do |codigo|
  crear_pelicula_api(codigo)
end

Dado('que existe la serie {string} y el capítulo con código {string}') do |codigo_serie, codigo_capitulo|
  crear_serie_api(codigo_serie, [[codigo_capitulo, 1]])
end

Dado('que existe la serie {string} y los capítulos con códigos {string} y {string}') do |codigo_serie, codigo_capitulo1, codigo_capitulo2|
  crear_serie_api(codigo_serie, [[codigo_capitulo1, 1], [codigo_capitulo2, 2]])
end

Dado('que existe la miniserie {string} y el capítulo con código {string}') do |codigo_miniserie, codigo_capitulo|
  crear_miniserie_api(codigo_miniserie, codigo_capitulo, 1)
end

Dado('el usuario {string} visualizó el contenido {string}') do |email, codigo|
  post '/visualizaciones',
       { email: email, codigo: codigo }.to_json,
       { 'CONTENT_TYPE' => 'application/json' }
end

Dado('el usuario {string} no visualizó el contenido {string}') do |_email, _codigo|
end

Dado('el usuario {string} ya calificó la película {string} con {int}') do |email, codigo, puntaje|
  calificacion_previa(email, codigo, puntaje)
end

Cuando(/^el usuario "([^"]*)" (?:califica|intenta calificar) (?:la película|el capítulo|el contenido) "([^"]*)" con (.*)$/) do |email, codigo, raw_puntaje|
  calificar(email, codigo, parsear_puntaje(raw_puntaje))
end

Cuando(/^el usuario "([^"]*)" intenta calificar (?:la película|el capítulo|el contenido) "([^"]*)" sin indicar la calificación$/) do |email, codigo|
  calificar(email, codigo, nil)
end

Entonces(/^el sistema confirma el registro de la calificación (\d+) para (?:la película|el capítulo) "([^"]*)"$/) do |puntaje, codigo|
  respuesta = @respuestas_calificaciones.find do |r|
    r[:codigo] == codigo && r[:puntaje] == puntaje && r[:status] == 201
  end
  expect(respuesta).not_to be_nil
  expect(respuesta[:body]['puntaje']).to eq(puntaje)
end

Entonces('el sistema rechaza el registro') do
  expect([400, 404, 409]).to include(last_response.status)
end

# rubocop:enable Layout/LineLength
