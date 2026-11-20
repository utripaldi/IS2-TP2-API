require_relative './abstract_repository'
require_relative './repositorio_temporadas'

class RepositorioSeries < AbstractRepository
  self.table_name = :series
  self.model_class = 'Serie'

  def save(serie)
    super
    guardar_temporadas(serie)
    serie
  end

  def buscar_por_codigo(codigo)
    serie = dataset.first(codigo: codigo.to_s)
    serie.nil? ? nil : load_object(serie)
  end

  protected

  def load_object(a_hash)
    serie = construir_serie(a_hash)
    serie.temporadas = temporadas_de(a_hash)
    serie
  end

  def construir_serie(a_hash)
    serie = Serie.new(a_hash[:codigo], a_hash[:titulo], a_hash[:genero], a_hash[:anio])
    serie.id = a_hash[:id]
    serie.actualizar_fecha_hora(a_hash[:fecha_hora_actualizacion])
    serie
  end

  def temporadas_de(a_hash)
    temporadas = RepositorioTemporadas.new.buscar_por_contenido('Serie', a_hash[:id])
    temporadas.to_h { |temporada| [temporada.numero, temporada] }
  end

  def changeset(serie)
    {
      codigo: serie.codigo,
      titulo: serie.titulo,
      genero: serie.genero,
      anio: serie.anio,
      fecha_hora_actualizacion: serie.fecha_hora_actualizacion
    }
  end

  private

  def guardar_temporadas(serie)
    repositorio_temporadas = RepositorioTemporadas.new
    serie.temporadas.each_value do |temporada|
      repositorio_temporadas.save(temporada, contenido: serie)
    end
  end
end
