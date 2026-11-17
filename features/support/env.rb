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

Sinatra::Application.set :sistema,
                         Sistema.new(RepositorioUsuarios.new, RepositorioPeliculas.new,
                                     RepositorioMiniseries.new, RepositorioCapitulos.new,
                                     RepositorioSeries.new, RepositorioVisualizaciones.new,
                                     NotificadorMock.new, RepositorioCalificaciones.new,
                                     ProveedorClimaMock.new)

include Rack::Test::Methods
def app
  Sinatra::Application
end


After do |_scenario|
  Faraday.post('/reset')
  notificador = Sinatra::Application.settings.sistema.notificador
  notificador.reset if notificador.respond_to?(:reset)
end
