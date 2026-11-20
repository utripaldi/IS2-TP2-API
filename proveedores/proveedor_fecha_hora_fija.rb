require 'time'
require_relative 'proveedor_fecha_hora'

class ProveedorFechaHoraFija < ProveedorFechaHora
  attr_accessor :fecha

  def initialize(fecha)
    super()
    @fecha = fecha.is_a?(String) ? Time.parse(fecha) : fecha
  end

  def hoy
    @fecha
  end
end
