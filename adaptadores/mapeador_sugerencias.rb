require_relative './mapeador_sugerencia_detallada'
require_relative '../dominio/sugerencia_detallada'

class MapeadorSugerencias
  def self.to_json(sugerencias)
    return [] if sugerencias.nil? || sugerencias.empty?

    sugerencias.map { |sug| mapear_sugerencia(sug) }
  end

  def self.mapear_sugerencia(sug)
    if sug.is_a?(SugerenciaDetallada)
      MapeadorSugerenciaDetallada.to_json(sug)
    else
      sug
    end
  end
end
