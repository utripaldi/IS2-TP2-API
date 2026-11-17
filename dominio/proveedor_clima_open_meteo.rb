require 'faraday'
require 'json'
require 'semantic_logger'
require_relative './proveedor_clima'
require_relative './pronostico'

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

    prob = extraer_probabilidades(response)
    prob ? Pronostico.new(prob[0], prob[1], prob[2]) : pronostico_por_defecto
  rescue StandardError => e
    @logger.error("Error al consultar API de clima Open-Meteo: #{e.message}")
    pronostico_por_defecto
  end

  private

  def extraer_probabilidades(response)
    return nil unless response&.status == 200

    datos = JSON.parse(response.body)
    prob = datos.dig('daily', 'precipitation_probability_max')
    prob if prob.is_a?(Array) && prob.size >= 3
  end

  def pronostico_por_defecto
    Pronostico.new(0, 0, 0)
  end
end
