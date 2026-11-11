require_relative './abstract_repository'
require_relative './repositorio_temporadas'

class RepositorioMiniseries < AbstractRepository
  self.table_name = :miniseries
  self.model_class = 'Miniserie'

  def save(miniserie)
    super
    guardar_temporada(miniserie)
    miniserie
  end

  def buscar_por_codigo(codigo)
    miniserie = dataset.first(codigo: codigo.to_s)
    miniserie.nil? ? nil : load_object(miniserie)
  end

  protected

  def load_object(a_hash)
    miniserie = Miniserie.new(
      a_hash[:codigo],
      a_hash[:titulo],
      a_hash[:genero],
      a_hash[:anio],
      a_hash[:id]
    )
    temporada = RepositorioTemporadas.new
                                     .buscar_por_contenido('Miniserie', a_hash[:id])
                                     .first
    miniserie.temporada = temporada unless temporada.nil?
    miniserie
  end

  def changeset(miniserie)
    {
      codigo: miniserie.codigo,
      titulo: miniserie.titulo,
      genero: miniserie.genero,
      anio: miniserie.anio
    }
  end

  private

  def guardar_temporada(miniserie)
    repositorio_temporadas = RepositorioTemporadas.new
    repositorio_temporadas.save(miniserie.temporada, contenido: miniserie)
  end
end
