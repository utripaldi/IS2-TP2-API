require 'faraday'
require 'json'
require 'semantic_logger'
require_relative './proveedor_omdb'
require_relative '../dominio/detalles_omdb'
require_relative '../dominio/errores'

class ProveedorOmdbApi < ProveedorOmdb
  URL_OMDB = 'https://www.omdbapi.com/'.freeze

  def initialize(api_key = nil, url = nil, http_client = nil)
    super()
    @api_key = api_key || ENV['OMDB_API_KEY']
    @url = url || URL_OMDB
    @client = http_client || Faraday.new
    @logger = SemanticLogger['ProveedorOmdbApi']
  end

  def obtener_detalles(titulo)
    @logger.info("Consultando OMDB para #{titulo} en #{@url}")
    response = @client.get(@url, { apikey: @api_key, t: titulo })
    @logger.info("Respuesta de OMDB (status #{response&.status}): #{response&.body}")
    return nil unless response&.status == 200

    datos = JSON.parse(response.body)
    return nil unless datos['Response'] == 'True'

    construir_detalles(datos)
  rescue StandardError => e
    @logger.error("Error al consultar API de OMDB: #{e.message}")
    nil
  end

  private

  def construir_detalles(datos)
    director = datos['Director']
    actores = datos['Actors']
    sinopsis = datos['Plot']
    return nil if [director, actores, sinopsis].any? { |val| val.nil? || val.to_s.strip.empty? }

    DetallesOmdb.new(
      director: director,
      actores: actores,
      sinopsis: sinopsis
    )
  end
end
