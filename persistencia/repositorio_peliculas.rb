require_relative './abstract_repository'

class RepositorioPeliculas < AbstractRepository
  self.table_name = :peliculas
  self.model_class = 'Pelicula'

  def buscar_por_codigo(codigo)
    pelicula = dataset.first(codigo: codigo.to_s)
    pelicula.nil? ? nil : load_object(pelicula)
  end

  protected

  def load_object(a_hash)
    Pelicula.new(a_hash[:codigo], a_hash[:titulo], a_hash[:genero], a_hash[:anio], a_hash[:id])
  end

  def changeset(pelicula)
    {
      codigo: pelicula.codigo,
      titulo: pelicula.titulo,
      genero: pelicula.genero,
      anio: pelicula.anio
    }
  end
end
