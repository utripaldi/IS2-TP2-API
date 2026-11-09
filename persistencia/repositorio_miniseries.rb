require_relative './abstract_repository'
require_relative './repositorio_capitulos'

class RepositorioMiniseries < AbstractRepository
  self.table_name = :miniseries
  self.model_class = 'Miniserie'

  def save(miniserie)
    super
    guardar_capitulos(miniserie)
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
    cargar_capitulos(miniserie)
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

  def cargar_capitulos(miniserie)
    repositorio_capitulos = RepositorioCapitulos.new
    capitulos = repositorio_capitulos.buscar_por_miniserie_id(miniserie.id, miniserie.codigo)
    capitulos.each do |capitulo|
      miniserie.agregar_capitulo(capitulo)
    end
  end

  def guardar_capitulos(miniserie)
    repositorio_capitulos = RepositorioCapitulos.new
    miniserie.capitulos.each_value do |capitulo|
      repositorio_capitulos.save(capitulo)
    end
  end
end
