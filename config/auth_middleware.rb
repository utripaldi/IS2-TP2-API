require 'json'
require 'rack'

class AuthMiddleware
  RUTAS_PUBLICAS = ['/health', '/version', '/openapi.json', '/swagger'].freeze

  ENDPOINTS_BOT = [
    { method: 'GET', path: %r{\A/usuarios} },
    { method: 'POST', path: %r{\A/usuarios} },
    { method: 'POST', path: %r{\A/calificaciones} },
    { method: 'GET', path: %r{\A/sugerencias} },
    { method: 'POST', path: %r{\A/lista} },
    { method: 'GET', path: %r{\A/lista} },
    { method: 'DELETE', path: %r{\A/lista} },
    { method: 'GET', path: %r{\A/likes} },
    { method: 'GET', path: %r{\A/novedades} }
  ].freeze

  def initialize(app)
    @app = app
  end

  def call(env)
    req = Rack::Request.new(env)
    return @app.call(env) if acceso_libre?(req)

    api_key = req.get_header('HTTP_X_API_KEY')
    error = validar_acceso(api_key, req.request_method, req.path_info)
    return error if error

    @app.call(env)
  end

  private

  def acceso_libre?(req)
    req.options? || ruta_publica?(req.path_info)
  end

  def validar_acceso(api_key, method, path)
    return error_no_autorizado if api_key.to_s.empty?

    rol = identificar_rol(api_key)
    return error_no_autorizado unless rol

    return error_prohibido unless autorizado?(rol, method, path)

    nil
  end

  def ruta_publica?(path)
    RUTAS_PUBLICAS.any? { |pub| path == pub || path.start_with?("#{pub}/") }
  end

  def identificar_rol(key)
    return :bot if key == Configuration.bot_api_key
    return :admin if key == Configuration.admin_api_key

    nil
  end

  def autorizado?(rol, method, path)
    case rol
    when :admin
      true
    when :bot
      ENDPOINTS_BOT.any? { |e| e[:method] == method && e[:path].match?(path) }
    else
      false
    end
  end

  def error_no_autorizado
    error_response(401, 'No autorizado: API key invalida o ausente')
  end

  def error_prohibido
    error_response(403, 'Prohibido: Permisos insuficientes para este recurso')
  end

  def error_response(status, mensaje)
    [
      status,
      {
        'Content-Type' => 'application/json',
        'Access-Control-Allow-Origin' => '*',
        'Access-Control-Allow-Headers' =>
          'Origin, Content-Type, Accept, Authorization, X-Api-Key, cid'
      },
      [{ error: mensaje }.to_json]
    ]
  end
end
