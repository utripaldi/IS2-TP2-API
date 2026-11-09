require_relative './abstract_repository'
require_relative './repositorio_miniseries'

class RepositorioCapitulos < AbstractRepository
  self.table_name = :capitulos
  self.model_class = 'Capitulo'

  def buscar_por_codigo(codigo)
    capitulo = dataset.first(codigo: codigo.to_s)
    capitulo.nil? ? nil : load_object(capitulo)
  end

  def buscar_por_miniserie_id(miniserie_id, codigo_miniserie = nil)
    capitulos = dataset.where(miniserie_id: miniserie_id).all
    capitulos.map do |capitulo|
      cod_ms = codigo_miniserie || obtener_codigo_miniserie(capitulo[:miniserie_id])
      Capitulo.new(capitulo[:codigo], cod_ms, capitulo[:numero], capitulo[:id])
    end
  end

  def buscar_por_codigo_miniserie(codigo_miniserie)
    miniserie = RepositorioMiniseries.new.buscar_por_codigo(codigo_miniserie.to_s)
    return [] unless miniserie

    buscar_por_miniserie_id(miniserie.id, miniserie.codigo)
  end

  protected

  def load_object(a_hash)
    codigo_miniserie = obtener_codigo_miniserie(a_hash[:miniserie_id])
    Capitulo.new(a_hash[:codigo], codigo_miniserie, a_hash[:numero], a_hash[:id])
  end

  def changeset(capitulo)
    miniserie = RepositorioMiniseries.new.buscar_por_codigo(capitulo.codigo_miniserie.to_s)
    {
      codigo: capitulo.codigo,
      numero: capitulo.numero,
      miniserie_id: miniserie&.id
    }
  end

  private

  def obtener_codigo_miniserie(miniserie_id)
    return nil unless miniserie_id

    miniserie = RepositorioMiniseries.new.find(miniserie_id)
    miniserie&.codigo
  end
end
