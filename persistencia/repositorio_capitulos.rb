require_relative './abstract_repository'

class RepositorioCapitulos < AbstractRepository
  self.table_name = :capitulos
  self.model_class = 'Capitulo'

  def buscar_por_codigo(codigo)
    capitulo = dataset.first(codigo: codigo.to_s)
    capitulo.nil? ? nil : load_object(capitulo)
  end

  protected

  def load_object(a_hash)
    Capitulo.new(a_hash[:codigo], a_hash[:numero], a_hash[:id])
  end

  def changeset(capitulo)
    {
      codigo: capitulo.codigo,
      numero: capitulo.numero
    }
  end
end
