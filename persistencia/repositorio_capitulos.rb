require_relative './abstract_repository'

class RepositorioCapitulos < AbstractRepository
  self.table_name = :capitulos
  self.model_class = 'Capitulo'

  def buscar_por_codigo(codigo)
    capitulo = dataset.first(codigo: codigo.to_s)
    capitulo.nil? ? nil : load_object(capitulo)
  end

  def buscar_por_temporada(temporada_id)
    dataset.where(temporada_id: temporada_id).order(:numero).all.map { |fila| load_object(fila) }
  end

  def guardar_en_temporada(capitulo, temporada_id)
    @temporada_id = temporada_id
    save(capitulo)
  ensure
    @temporada_id = nil
  end

  protected

  def load_object(a_hash)
    Capitulo.new(a_hash[:codigo], a_hash[:numero], a_hash[:temporada_id], a_hash[:id],
                 a_hash[:created_on])
  end

  def changeset(capitulo)
    {
      codigo: capitulo.codigo,
      numero: capitulo.numero,
      temporada_id: capitulo.temporada_id || @temporada_id
    }
  end

  def insert_changeset(capitulo)
    super.merge(created_on: Time.now)
  end
end
