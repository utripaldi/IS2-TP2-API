require 'sinatra'
require 'sinatra/json'
require 'sequel'
require 'sinatra/custom_logger'
require 'uuid'
require_relative './config/configuration'
require_relative './config/middleware'
require_relative './config/auth_middleware'
require_relative './lib/version'
Dir[File.join(__dir__, 'proveedores', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'dominio', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'adaptadores', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'persistencia', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'notificacion', '*.rb')].each { |file| require file }

CARPETA_VISTAS = 'vistas'.freeze
FILEPATH_RELATIVO_OPENAPI = './openapi.json'.freeze
RUTAS_SILENCIOSAS = ['/version', '/health'].freeze

configure do
  customer_logger = Configuration.logger
  DB = Configuration.db # rubocop:disable  Lint/ConstantDefinitionInBlock
  DB.loggers << customer_logger
  set :logger, customer_logger
  set :default_content_type, :json
  set :environment, ENV['APP_MODE'].to_sym
  set :views, File.join(__dir__, CARPETA_VISTAS)
  notificador = NotificadorTelegram.new
  proveedor_fecha = ProveedorFechaHoraReal.new
  catalogo = Catalogo.new(RepositorioPeliculas.new, RepositorioCapitulos.new,
                          RepositorioMiniseries.new, RepositorioSeries.new,
                          proveedor_fecha)
  interacciones = Interacciones.new(RepositorioVisualizaciones.new,
                                    RepositorioCalificaciones.new)
  repo_usuarios = RepositorioUsuarios.new
  proveedor_omdb = ProveedorOmdbApi.new(Configuration.omdb_api_key)
  set :sistema, Sistema.new(repo_usuarios, catalogo, interacciones, notificador)
  set :servicio_listas, ServicioListas.new(repo_usuarios, catalogo, RepositorioListas.new)
  set :servicio_sugerencias, ServicioSugerencias.new(repo_usuarios, catalogo, interacciones,
                                                     ProveedorClimaOpenMeteo.new,
                                                     proveedor_omdb)
  use LogMiddleware
  use AuthMiddleware
  customer_logger.info('Iniciando sistema...')
end

def habilitar_cors(response)
  response.headers['Access-Control-Allow-Origin'] = '*'
  response.headers['Access-Control-Allow-Methods'] = 'GET, POST, PUT, DELETE, OPTIONS'
  response.headers['Access-Control-Allow-Headers'] =
    'Origin, Content-Type, Accept, Authorization, X-Api-Key, cid'
end

before do
  habilitar_cors(response)

  if !request.body.nil? && request.body.size.positive?
    request.body.rewind
    @params = JSON.parse(request.body.read, symbolize_names: true)
  end

  unless RUTAS_SILENCIOSAS.include?(request.path_info)
    params_log = @params || params
    logger.info("Entrada: #{request.request_method} #{request.path_info} - params: #{params_log}")
  end
end

after do
  unless RUTAS_SILENCIOSAS.include?(request.path_info)
    info_salida = "Salida: #{request.request_method} #{request.path_info} " \
                  "- status: #{response.status}"
    logger.info(info_salida)
  end
end

def sistema
  settings.sistema
end

def servicio_listas
  settings.servicio_listas
end

def servicio_sugerencias
  settings.servicio_sugerencias
end

def registrar_peliculas_desde_json(lista)
  cargadas = []
  lista.each do |datos|
    pelicula = MapeadorPelicula.desde_json(datos)
    next unless pelicula

    codigo = sistema.crear_pelicula(pelicula)
    cargadas << codigo if codigo
  end
  cargadas
end

def registrar_miniseries_desde_json(lista)
  cargadas = []
  lista.each do |datos|
    capitulo_nuevo = MapeadorCapitulo.desde_json(datos, datos[:codigo_miniserie])
    next unless capitulo_nuevo

    codigo = sistema.registrar_capitulo_miniserie(capitulo_nuevo)
    cargadas << codigo if codigo
  rescue DatoInvalidoError
    nil
  end
  cargadas
end

def registrar_series_desde_json(lista)
  cargadas = []
  lista.each do |datos|
    capitulo_nuevo = MapeadorCapitulo.desde_json(datos, datos[:codigo_serie])
    next unless capitulo_nuevo

    codigo = sistema.registrar_capitulo_serie(capitulo_nuevo)
    cargadas << codigo if codigo
  rescue DatoInvalidoError
    nil
  end
  cargadas
end

def endpoints_test_habilitados?
  ambiente = ENV['ENVIRONMENT'] || ENV['APP_MODE']
  ambiente != 'production'
end

def requerir_ambiente_test
  return if endpoints_test_habilitados?

  halt 404, { error: 'Not Found' }.to_json
end

options '*' do
  habilitar_cors(response)
  200
end

def servir_swagger
  erb :swagger
end

get '/version' do
  json({ version: Version.current, equipo: 'parana' })
end

get '/health' do
  DB.run('SELECT 1')
  status 200
  json({ status: 'ok', db: 'connected' })
rescue StandardError => e
  logger.error("Error en healthcheck: #{e.message}")
  status 500
  json({ status: 'error', db: e.message })
end

get '/openapi.json' do
  status 200
  send_file File.join(__dir__, FILEPATH_RELATIVO_OPENAPI)
end

get '/swagger' do
  content_type 'text/html'
  status 200
  servir_swagger
end

post '/reset' do
  requerir_ambiente_test
  sistema.reset
  servicio_listas.reset
  servicio_sugerencias.reset(ProveedorClimaOpenMeteo.new,
                             ProveedorOmdbApi.new(Configuration.omdb_api_key))
  sistema.forzar_fecha_hora(ProveedorFechaHoraReal.new)
  status 200
end

get '/usuarios' do
  usuarios = if params[:chat_id]
               usuario = sistema.buscar_usuario_por_chat_id(params[:chat_id])
               usuario ? [usuario] : []
             else
               sistema.usuarios
             end
  status 200
  json(usuarios.map do |u|
    { id: u.id, nombre: u.nombre, email: u.email, chat_id: u.chat_id, username: u.username }
  end)
end

post '/usuarios' do
  usuario = sistema.crear_usuario(@params[:email], @params[:nombre], @params[:chat_id],
                                  @params[:username])
  status 201
  { email: usuario.email, nombre: usuario.nombre, chat_id: usuario.chat_id,
    username: usuario.username }.to_json
rescue DatoInvalidoError, EmailInvalidoError => e
  logger.error("Error al crear usuario: #{e.message}")
  halt 400, { error: 'No se pudo crear el usuario' }.to_json
rescue UsuarioExistenteError => e
  logger.error("Error al crear usuario: #{e.message}")
  halt 409, { error: 'El usuario ya existe' }.to_json
end

post '/peliculas' do
  lista = @params.is_a?(Array) ? @params : [@params]
  cargadas = registrar_peliculas_desde_json(lista)

  if cargadas.any?
    status 201
    { cargadas: cargadas }.to_json
  else
    halt 400, { error: 'No se pudieron cargar las películas' }.to_json
  end
end

get '/peliculas' do
  peliculas = sistema.peliculas

  status 200
  json(peliculas.map do |p|
    { :codigo => p.codigo, :titulo => p.titulo, :genero => p.genero, :año => p.anio }
  end)
end

post '/miniseries' do
  lista = @params.is_a?(Array) ? @params : [@params]
  cargadas = registrar_miniseries_desde_json(lista)

  if cargadas.any?
    status 201
    { cargadas: cargadas }.to_json
  else
    halt 400, { error: 'No se pudieron cargar las miniseries' }.to_json
  end
end

get '/miniseries' do
  miniseries = sistema.miniseries

  status 200
  json(miniseries.map do |m|
    { :codigo => m.codigo, :titulo => m.titulo, :genero => m.genero, :año => m.anio,
      :capitulos => m.capitulos.values.map { |c| { :numero => c.numero, :codigo => c.codigo } } }
  end)
end

post '/series' do
  lista = @params.is_a?(Array) ? @params : [@params]
  cargadas = registrar_series_desde_json(lista)

  if cargadas.any?
    status 201
    { cargadas: cargadas }.to_json
  else
    halt 400, { error: 'No se pudieron cargar las series' }.to_json
  end
end

get '/series' do
  series = sistema.series

  status 200
  json(series.map do |s|
    { :codigo => s.codigo, :titulo => s.titulo, :genero => s.genero, :año => s.anio,
      :temporadas => s.temporadas.values.map do |t|
        capitulos = t.capitulos.values.map { |c| { :numero => c.numero, :codigo => c.codigo } }
        { :numero => t.numero, :capitulos => capitulos }
      end }
  end)
end

post '/visualizaciones' do
  sistema.registrar_visualizacion(@params[:email], @params[:codigo])
  status 201
  {}.to_json
rescue UsuarioInexistenteError, ContenidoInexistenteError
  halt 404, { error: 'No se encontró el usuario o el contenido' }.to_json
rescue StandardError => e
  logger.error("Error al registrar visualización: #{e.message}")
  halt 400, { error: 'No se pudo cargar la visualización' }.to_json
end

post '/calificaciones' do
  calificacion = sistema.registrar_calificacion(@params[:chat_id], @params[:codigo],
                                                @params[:puntaje])
  detalle = sistema.detalle_contenido(@params[:codigo])
  status 201
  { descripcion: detalle.descripcion, puntaje: calificacion.puntaje }.to_json
rescue VisualizacionInexistenteError
  halt 404, { error: 'No se encontró la visualización' }.to_json
rescue CalificacionExistenteError
  halt 409,
       { error: 'El contenido ya fue calificado' }.to_json
rescue DatoInvalidoError
  halt 400, { error: 'La calificación es inválida' }.to_json
end

get '/sugerencias' do
  sugerencias = servicio_sugerencias.obtener_sugerencias(params[:email])
  status 200
  json MapeadorSugerencias.to_json(sugerencias)
rescue UsuarioInexistenteError
  halt 404, { error: 'Usuario inexistente' }.to_json
end

post '/lista' do
  resultado = servicio_listas.agregar_a_mi_lista(@params[:email], @params[:titulo])

  status 201
  json MapeadorResultadoLista.to_json(resultado)
rescue UsuarioInexistenteError
  halt 404, { error: 'Usuario inexistente', codigo_error: 'usuario_inexistente' }.to_json
rescue ContenidoInexistenteError
  halt 404,
       { error: 'Contenido inexistente en el catálogo',
         codigo_error: 'contenido_inexistente' }.to_json
rescue LimiteListaSuperadoError
  halt 400,
       { error: 'Se alcanzó el límite máximo de 20 contenidos en la lista',
         codigo_error: 'lista_llena' }.to_json
rescue DatoInvalidoError => e
  halt 400, { error: e.message, codigo_error: 'datos_invalidos' }.to_json
end

get '/lista' do
  lista = servicio_listas.obtener_lista(params[:email])
  status 200
  json MapeadorLista.to_json(lista)
rescue UsuarioInexistenteError
  halt 404, { error: 'Usuario inexistente', codigo_error: 'usuario_inexistente' }.to_json
end

delete '/lista' do
  resultado = servicio_listas.quitar_de_mi_lista(@params[:email], @params[:titulo])

  status 200
  json MapeadorResultadoLista.to_json(resultado)
rescue UsuarioInexistenteError
  halt 404, { error: 'Usuario inexistente', codigo_error: 'usuario_inexistente' }.to_json
rescue ContenidoNoEnListaError
  halt 404,
       { error: 'El contenido no se encontraba en la lista',
         codigo_error: 'contenido_no_en_lista' }.to_json
end

get '/likes' do
  likes = sistema.consultar_likes(params[:email])
  status 200
  json MapeadorLikes.to_json(likes)
rescue UsuarioInexistenteError
  halt 404, { error: 'Usuario inexistente', codigo_error: 'usuario_inexistente' }.to_json
end

post '/forzar-sugerencias' do
  requerir_ambiente_test

  algoritmo = @params ? @params[:algoritmo] : nil
  servicio_sugerencias.forzar_algoritmo(algoritmo)
  status 200
  { status: 'ok', algoritmo_fijado: algoritmo }.to_json
end

post '/forzar-clima' do
  requerir_ambiente_test

  clima = @params ? @params[:clima] : nil

  proveedor_clima = if clima.nil?
                      ProveedorClimaOpenMeteo.new
                    else
                      mock = ProveedorClimaMock.new
                      mock.forzar(clima)
                      mock
                    end
  servicio_sugerencias.forzar_clima(proveedor_clima)
  status 200
  { status: 'ok', clima_fijado: clima }.to_json
end

post '/forzar-fecha-hora' do
  requerir_ambiente_test

  fecha = @params ? @params[:fecha] : nil
  proveedor_fecha = if fecha.nil?
                      ProveedorFechaHoraReal.new
                    else
                      ProveedorFechaHoraFija.new(fecha)
                    end
  sistema.forzar_fecha_hora(proveedor_fecha)
  status 200
  { status: 'ok', fecha_fijada: fecha }.to_json
end

get '/novedades' do
  novedades = sistema.obtener_novedades
  status 200
  json MapeadorNovedades.to_json(novedades)
end

get '/reportes/calificaciones' do
  reporte = sistema.reporte_calificaciones
  status 200
  json MapeadorReporteCalificaciones.to_json(reporte)
end
