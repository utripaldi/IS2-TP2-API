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
    serie = Serie.new(
      a_hash[:codigo],
      a_hash[:titulo],
      a_hash[:genero],
      a_hash[:anio],
      a_hash[:id]
    )
    temporadas = RepositorioTemporadas.new
                                      .buscar_por_contenido('Serie', a_hash[:id])

    temporadas = temporadas.to_h { |temporada| [temporada.numero, temporada] }
    serie.temporadas = temporadas unless temporadas.nil?
    serie
  end

  def changeset(serie)
    {
      codigo: serie.codigo,
      titulo: serie.titulo,
      genero: serie.genero,
      anio: serie.anio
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
