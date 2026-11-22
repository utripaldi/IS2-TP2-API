# rubocop:disable all
ENV['APP_MODE'] = 'test'
require 'rack/test'
require 'rspec/expectations'
require_relative '../../app.rb'
require_relative '../../spec/notificacion/notificador_mock'
require 'faraday'

DB = Configuration.db
Sequel.extension :migration
logger = Configuration.logger
db = Configuration.db
db.loggers << logger
Sequel::Migrator.run(db, 'db/migrations')

catalogo = Catalogo.new(RepositorioPeliculas.new, RepositorioCapitulos.new,
                        RepositorioMiniseries.new, RepositorioSeries.new,
                        ProveedorFechaHoraReal.new)
interacciones = Interacciones.new(RepositorioVisualizaciones.new,
                                  RepositorioCalificaciones.new)
Sinatra::Application.set :sistema,
                         Sistema.new(RepositorioUsuarios.new, catalogo, interacciones,
                                     NotificadorMock.new)
Sinatra::Application.set :servicio_sugerencias,
                         ServicioSugerencias.new(RepositorioUsuarios.new, catalogo, interacciones,
                                                 ProveedorClimaMock.new,
                                                 ProveedorOmdbApi.new(Configuration.omdb_api_key))

class TestAuthHelperMiddleware
  ADMIN_PREFIXES = ['/peliculas', '/series', '/miniseries', '/visualizaciones',
                      '/reportes', '/reset', '/forzar'].freeze

  def initialize(app)
    @app = app
  end

  def call(env)
    unless env['HTTP_X_API_KEY']
      path = env['PATH_INFO']
      key = if ADMIN_PREFIXES.any? { |prefix| path.start_with?(prefix) }
              Configuration.admin_api_key
            else
              Configuration.bot_api_key
            end
      env['HTTP_X_API_KEY'] = key
    end
    @app.call(env)
  end

  def settings
    @app.settings
  end
end

include Rack::Test::Methods
def app
  @test_app ||= TestAuthHelperMiddleware.new(Sinatra::Application)
end


After do |_scenario|
  Faraday.post('/reset')
  notificador = Sinatra::Application.settings.sistema.notificador
  notificador.reset if notificador.respond_to?(:reset)
end
