def registrar_visualizacion(email, codigo)
  post '/visualizaciones', { email: email, codigo: codigo }.to_json, { 'CONTENT_TYPE' => 'application/json' }
  last_response.status
end

Dado(
  'que existe el usuario registrado con mail {string}, nombre {string} y chat_id {string}'
) do |email, nombre, chat_id|
  @email = email
  @nombre = nombre
  @chat_id = chat_id
  usuario = RepositorioUsuarios.new.buscar_por_email(email)
  unless usuario
    usuario = Usuario.new(email, nombre, chat_id, "@#{nombre.downcase}")
    RepositorioUsuarios.new.save(usuario)
  end
end

Dado(
  'que existe la miniserie {string} con título {string} ' \
  'y el capítulo con código {string} y número {int}'
) do |cod_ms, titulo, cod_cap, numero|
  @mensaje_esperado =
    "🎬✨ ¡Hola, #{@nombre}! Acabás de ver el capítulo #{numero} de #{titulo}. " \
    '¿Qué te pareció?'
  miniserie = RepositorioMiniseries.new.buscar_por_codigo(cod_ms)
  unless miniserie
    miniserie = Miniserie.new(cod_ms, titulo, 'Drama', 2019)
    RepositorioMiniseries.new.save(miniserie)
  end
  capitulo = RepositorioCapitulos.new.buscar_por_codigo(cod_cap)
  unless capitulo
    capitulo = Capitulo.new(cod_cap, numero)
    miniserie.agregar_capitulo(capitulo, ProveedorFechaHoraReal.new.obtener_fecha_hora)
    RepositorioMiniseries.new.save(miniserie)
  end
end

Dado('que existe la película con código {string} y título {string}') do |codigo, titulo|
  pelicula = RepositorioPeliculas.new.buscar_por_codigo(codigo)
  unless pelicula
    pelicula = Pelicula.new(codigo, titulo, 'Ficción', 2010)
    RepositorioPeliculas.new.save(pelicula)
  end
end

Dado(
  'que existe la serie {string} con título {string} ' \
  'y el capítulo con código {string} y número {int}'
) do |cod_serie, titulo, cod_cap, numero|
  @mensaje_esperado =
    "🎬✨ ¡Hola, #{@nombre}! Acabás de ver el capítulo #{numero} " \
    "de la temporada 1 de #{titulo}. ¿Qué te pareció?"
  serie = RepositorioSeries.new.buscar_por_codigo(cod_serie)
  unless serie
    serie = Serie.new(cod_serie, titulo, 'Comedia', 2000)
    RepositorioSeries.new.save(serie)
  end
  capitulo = RepositorioCapitulos.new.buscar_por_codigo(cod_cap)
  unless capitulo
    capitulo = Capitulo.new(cod_cap, numero)
    serie.agregar_capitulo(capitulo, 1, ProveedorFechaHoraReal.new.obtener_fecha_hora)
    RepositorioSeries.new.save(serie)
  end
end

Dado('que no existe ningún usuario con mail {string}') do |email|
  expect(RepositorioUsuarios.new.buscar_por_email(email)).to be_nil
end

Dado('existe la película con código {string}') do |codigo|
  pelicula = RepositorioPeliculas.new.buscar_por_codigo(codigo)
  unless pelicula
    pelicula = Pelicula.new(codigo, 'Inception', 'Ficción', 2010)
    RepositorioPeliculas.new.save(pelicula)
  end
end

Dado('que no existe ningún contenido con código {string}') do |codigo|
  expect(RepositorioPeliculas.new.buscar_por_codigo(codigo)).to be_nil
  expect(RepositorioCapitulos.new.buscar_por_codigo(codigo)).to be_nil
end

Cuando('se registra la visualización de {string} para el usuario {string}') do |codigo, email|
  registrar_visualizacion(email, codigo)
end

Cuando(
  'se intenta registrar la visualización de {string} para el usuario {string}'
) do |codigo, email|
  registrar_visualizacion(email, codigo)
end

Cuando('se intenta registrar una visualización con los siguientes datos:') do |tabla|
  @respuestas = tabla.hashes.map do |fila|
    registrar_visualizacion(fila['Email'], fila['Código Contenido'])
  end
end

Entonces('el sistema confirma el registro de la visualización') do
  expect(last_response.status).to eq(201)
end

Entonces('se envía un mensaje notificando al usuario') do
  sistema = app.settings.sistema
  expect(sistema.notificador).not_to be_nil
  expect(sistema.notificador.mensajes_enviados).not_to be_empty
  ultimo = sistema.notificador.ultimo_mensaje
  expect(ultimo[:chat_id]).to eq(@chat_id || '123456')
  expect(ultimo[:mensaje]).to eq(@mensaje_esperado) if @mensaje_esperado
end

Entonces('el sistema rechaza la visualización indicando que el usuario no existe') do
  expect(last_response.status).to eq(404)
end

Entonces('el sistema rechaza la visualización indicando que el contenido no existe') do
  expect(last_response.status).to eq(404)
end

Entonces('el sistema rechaza la visualización por datos inválidos') do
  expect(@respuestas).to all(eq(404))
end
