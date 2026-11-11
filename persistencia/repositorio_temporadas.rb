require_relative './abstract_repository'
require_relative './repositorio_capitulos'

class RepositorioTemporadas < AbstractRepository
  self.table_name = :temporadas
  self.model_class = 'Temporada'

  def buscar_por_contenido(contenido_tipo, contenido_id)
    dataset
      .where(contenido_tipo: contenido_tipo, contenido_id: contenido_id)
      .order(:numero)
      .all
      .map { |fila| load_object(fila) }
  end

  def save(temporada, contenido:)
    @contenido = contenido
    super(temporada)
    guardar_capitulos(temporada)
    temporada
  ensure
    @contenido = nil
  end

  protected

  def load_object(a_hash)
    temporada = Temporada.new(a_hash[:numero], a_hash[:id])
    RepositorioCapitulos.new.buscar_por_temporada(temporada.id).each do |capitulo|
      temporada.capitulos[capitulo.codigo] = capitulo
    end
    temporada
  end

  def changeset(temporada)
    {
      numero: temporada.numero,
      contenido_tipo: @contenido.class.name,
      contenido_id: @contenido.id
    }
  end

  def guardar_capitulos(temporada)
    repositorio_capitulos = RepositorioCapitulos.new
    temporada.capitulos.each_value do |capitulo|
      repositorio_capitulos.guardar_en_temporada(capitulo, temporada.id)
    end
  end
end
