require_relative './proveedor_omdb'
require_relative '../dominio/detalles_omdb'

class ProveedorOmdbMock < ProveedorOmdb
  def initialize
    super()
    @datos = {}
  end

  def registrar(titulo, director:, actores:, sinopsis:)
    @datos[normalizar(titulo)] = DetallesOmdb.new(
      director: director,
      actores: actores,
      sinopsis: sinopsis
    )
  end

  def obtener_detalles(titulo)
    @datos[normalizar(titulo)]
  end

  private

  def normalizar(titulo)
    titulo.to_s.strip.downcase
  end
end
