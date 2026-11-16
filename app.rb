require 'sinatra'
require 'sinatra/json'
require 'sequel'
require 'sinatra/custom_logger'
require_relative './config/configuration'
require_relative './lib/version'
Dir[File.join(__dir__, 'dominio', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'persistencia', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'notificacion', '*.rb')].each { |file| require file }

CARPETA_VISTAS = 'vistas'.freeze
FILEPATH_RELATIVO_OPENAPI = './openapi.json'.freeze

configure do
  customer_logger = Configuration.logger
  DB = Configuration.db # rubocop:disable  Lint/ConstantDefinitionInBlock
  DB.loggers << customer_logger
  set :logger, customer_logger
  set :default_content_type, :json
  set :environment, ENV['APP_MODE'].to_sym
  set :views, File.join(__dir__, CARPETA_VISTAS)
  notificador = NotificadorTelegram.new
  set :sistema,
      Sistema.new(RepositorioUsuarios.new, RepositorioPeliculas.new, RepositorioMiniseries.new,
                  RepositorioCapitulos.new, RepositorioSeries.new,
                  RepositorioVisualizaciones.new, notificador, RepositorioCalificaciones.new)
  customer_logger.info('Iniciando sistema...')
end

def habilitar_cors(response)
  response.headers['Access-Control-Allow-Origin'] = '*'
  response.headers['Access-Control-Allow-Methods'] = 'GET, POST, PUT, DELETE, OPTIONS'
  response.headers['Access-Control-Allow-Headers'] = 'Origin, Content-Type, Accept, Authorization'
end

before do
  habilitar_cors(response)

  if !request.body.nil? && request.body.size.positive?
    request.body.rewind
    @params = JSON.parse(request.body.read, symbolize_names: true)
  end
end

def sistema
  settings.sistema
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
  logger.debug('POST /reset')
  sistema.reset
  status 200
end

get '/usuarios' do
  logger.debug("GET /usuarios: #{@params}")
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
  logger.debug("POST /usuarios: #{@params}")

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
  logger.debug("POST /peliculas: #{@params}")

  lista = @params.is_a?(Array) ? @params : [@params]
  cargadas = sistema.crear_peliculas(lista)

  if cargadas.any?
    status 201
    { cargadas: cargadas }.to_json
  else
    halt 400, { error: 'No se pudieron cargar las películas' }.to_json
  end
end

get '/peliculas' do
  logger.debug('GET /peliculas')

  peliculas = sistema.peliculas

  status 200
  json(peliculas.map do |p|
    { :codigo => p.codigo, :titulo => p.titulo, :genero => p.genero, :año => p.anio }
  end)
end

post '/miniseries' do
  logger.debug("POST /miniseries: #{@params}")

  lista = @params.is_a?(Array) ? @params : [@params]
  cargadas = sistema.registrar_capitulos_miniserie(lista)

  if cargadas.any?
    status 201
    { cargadas: cargadas }.to_json
  else
    halt 400, { error: 'No se pudieron cargar las miniseries' }.to_json
  end
end

get '/miniseries' do
  logger.debug('GET /miniseries')

  miniseries = sistema.miniseries

  status 200
  json(miniseries.map do |m|
    { :codigo => m.codigo, :titulo => m.titulo, :genero => m.genero, :año => m.anio,
      :capitulos => m.capitulos.values.map { |c| { :numero => c.numero, :codigo => c.codigo } } }
  end)
end

post '/series' do
  logger.debug("POST /series: #{@params}")

  lista = @params.is_a?(Array) ? @params : [@params]
  cargadas = sistema.registrar_capitulos_serie(lista)

  if cargadas.any?
    status 201
    { cargadas: cargadas }.to_json
  else
    halt 400, { error: 'No se pudieron cargar las series' }.to_json
  end
end

post '/visualizaciones' do
  logger.debug("POST /visualizaciones: #{@params}")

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
  logger.debug("POST /calificaciones: #{@params}")

  calificacion = sistema.registrar_calificacion(@params[:chat_id], @params[:codigo],
                                                @params[:puntaje])
  detalle = sistema.detalle_contenido(@params[:codigo])
  status 201
  { titulo: detalle&.titulo, tipo: detalle&.tipo, capitulo: detalle&.capitulo,
    temporada: detalle&.temporada, puntaje: calificacion.puntaje }.to_json
rescue VisualizacionInexistenteError
  halt 404, { error: 'No se encontró la visualización' }.to_json
rescue CalificacionExistenteError
  halt 409,
       { error: 'El contenido ya fue calificado' }.to_json
rescue DatoInvalidoError
  halt 400, { error: 'La calificación es inválida' }.to_json
end

get '/sugerencias' do
  logger.debug("GET /sugerencias: #{params}")

  sugerencias = sistema.obtener_sugerencias(params[:email])
  status 200
  json(sugerencias)
rescue UsuarioInexistenteError
  halt 404, { error: 'Usuario inexistente' }.to_json
end

post '/forzar-sugerencias' do
  requerir_ambiente_test
  logger.debug("POST /forzar-sugerencias: #{@params}")

  algoritmo = @params ? @params[:algoritmo] : nil
  sistema.forzar_algoritmo_sugerencias(algoritmo)
  status 200
  { status: 'ok', algoritmo_fijado: algoritmo }.to_json
end

get '/novedades' do
  logger.debug("GET /novedades: #{params}")

  novedades = sistema.obtener_novedades
  status 200
  json(novedades.map do |contenido|
    {
      codigo: contenido.codigo,
      titulo: contenido.titulo,
      anio: contenido.anio,
      tipo: contenido.class.name.downcase
    }
  end)
end
