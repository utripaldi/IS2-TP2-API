require 'date'
require_relative 'proveedor_fecha'

class ProveedorFechaFija < ProveedorFecha
  attr_accessor :fecha

  def initialize(fecha)
    super()
    @fecha = fecha.is_a?(String) ? Date.parse(fecha) : fecha
  end

  def hoy
    @fecha
  end
end
