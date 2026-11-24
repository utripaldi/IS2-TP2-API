require_relative './mapeador_sugerencia_detallada'
require_relative './mapeador_sugerencia_likes'
require_relative './mapeador_sugerencia_clima'
require_relative '../dominio/sugerencia_detallada'
require_relative '../dominio/sugerencia_likes'
require_relative '../dominio/sugerencia_clima'

class MapeadorSugerencias
  def self.to_json(sugerencias)
    return [] if sugerencias.nil? || sugerencias.empty?

    sugerencias.map { |sug| mapear_sugerencia(sug) }
  end

  def self.mapear_sugerencia(sug)
    case sug
    when SugerenciaDetallada
      MapeadorSugerenciaDetallada.to_json(sug)
    when SugerenciaLikes
      MapeadorSugerenciaLikes.to_json(sug)
    when SugerenciaClima
      MapeadorSugerenciaClima.to_json(sug)
    else
      sug
    end
  end
end
