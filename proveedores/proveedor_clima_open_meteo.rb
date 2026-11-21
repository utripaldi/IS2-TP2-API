require 'faraday'
require 'json'
require 'semantic_logger'
require_relative '../dominio/proveedor_clima'
require_relative '../dominio/pronostico'
require_relative '../dominio/errores'

class ProveedorClimaOpenMeteo < ProveedorClima
  LATITUD_CABA = -34.6037
  LONGITUD_CABA = -58.3816
  DIAS_PRONOSTICO = 3

  URL_PRONOSTICO = 'https://api.open-meteo.com/v1/forecast'.freeze
  PARAMS_POR_DEFECTO = {
    latitude: LATITUD_CABA,
    longitude: LONGITUD_CABA,
    daily: 'precipitation_probability_max',
    forecast_days: DIAS_PRONOSTICO
  }.freeze

  def initialize(url = nil, http_client = nil)
    super()
    @url = url || URL_PRONOSTICO
    @client = http_client || Faraday.new
    @logger = SemanticLogger['ProveedorClimaOpenMeteo']
  end

  def obtener_pronostico
    @logger.info("Consultando pronóstico a Open-Meteo en #{@url}")
    response = @client.get(@url, PARAMS_POR_DEFECTO)
    @logger.info("Respuesta de Open-Meteo (status #{response&.status}): #{response&.body}")
    validar_respuesta(response)

    prob = extraer_probabilidades(response)
    raise ErrorConsultaClima unless prob

    Pronostico.new(prob[0], prob[1], prob[2])
  rescue StandardError => e
    @logger.error("Error al consultar API de clima Open-Meteo: #{e.message}")
    raise ErrorConsultaClima
  end

  private

  def validar_respuesta(response)
    return if response&.status == 200

    raise ErrorConsultaClima
  end

  def extraer_probabilidades(response)
    datos = JSON.parse(response.body)
    prob = datos.dig('daily', 'precipitation_probability_max')
    prob if prob.is_a?(Array) && prob.size >= 3
  end
end
