GRUPOS_LISTA = {
  'Películas' => :peliculas,
  'Series' => :series,
  'Miniseries' => :miniseries
}.freeze

def parsear_respuesta_lista
  JSON.parse(last_response.body, symbolize_names: true)
rescue JSON::ParserError
  {}
end

def grupos_lista_vacios
  { peliculas: [], series: [], miniseries: [] }
end

def contenido_lista_desde(fila)
  {
    titulo: fila['Título'],
    genero: fila['Género'],
    anio: fila['Año'].to_i
  }
end

def agrupar_contenidos_esperados(tabla)
  tabla.hashes.each_with_object(grupos_lista_vacios) do |fila, grupos|
    grupo = GRUPOS_LISTA.fetch(fila['Tipo'])
    grupos[grupo] << contenido_lista_desde(fila)
  end
end

def registrar_pelicula_lista(codigo, fila)
  pelicula = Pelicula.new(codigo, fila['Título'], fila['Género'], fila['Año'].to_i)
  RepositorioPeliculas.new.save(pelicula)
end

def registrar_serie_lista(codigo, fila)
  serie = Serie.new(codigo, fila['Título'], fila['Género'], fila['Año'].to_i)
  RepositorioSeries.new.save(serie)
end

def registrar_miniserie_lista(codigo, fila)
  miniserie = Miniserie.new(codigo, fila['Título'], fila['Género'], fila['Año'].to_i)
  RepositorioMiniseries.new.save(miniserie)
end

def registrar_contenido_lista(fila, indice)
  codigo = "A#{indice + 1}"
  case fila['Tipo']
  when 'Película'
    registrar_pelicula_lista(codigo, fila)
  when 'Serie'
    registrar_serie_lista(codigo, fila)
  when 'Miniserie'
    registrar_miniserie_lista(codigo, fila)
  else
    raise "Tipo de contenido desconocido: #{fila['Tipo']}"
  end
end

Dado('que existen los siguientes contenidos en el catálogo:') do |tabla|
  tabla.hashes.each_with_index do |fila, indice|
    registrar_contenido_lista(fila, indice)
  end
end

Dado(/^el usuario "([^"]*)" tiene en su lista (.+,.+)$/) do |email, titulos|
  titulos.scan(/"([^"]+)"/).flatten.each do |titulo|
    agregar_a_lista(email, titulo)
    expect(last_response.status).to eq(201)
  end
end

Dado('que el usuario {string} no tiene contenidos en su lista') do |email|
  usuario = RepositorioUsuarios.new.buscar_por_email(email)
  expect(usuario).not_to be_nil
  repositorio = RepositorioListas.new
  repositorio.save(Lista.new(usuario))
  expect(repositorio.buscar_por_usuario(usuario).contenidos).to be_empty
end

Cuando('el usuario {string} consulta su lista') do |email|
  get '/lista', { email: email }
  @respuesta_lista = parsear_respuesta_lista
end

Entonces('se presentan los siguientes contenidos en su lista:') do |tabla|
  expect(last_response.status).to eq(200)
  expect(@respuesta_lista).to eq(agrupar_contenidos_esperados(tabla))
end

Entonces('se devuelve una lista vacía') do
  expect(last_response.status).to eq(200)
  expect(@respuesta_lista).to eq(grupos_lista_vacios)
end

Entonces('el sistema rechaza la solicitud indicando que el usuario no existe') do
  expect(last_response.status).to eq(404)
  expect(@respuesta_lista[:error]).to match(/usuario inexistente/i)
end
