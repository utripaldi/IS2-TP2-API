require 'time'
require_relative '../dominio/proveedor_fecha_hora'

class ProveedorFechaHoraFija < ProveedorFechaHora
  attr_accessor :fecha_hora

  def initialize(fecha)
    super()
    @fecha_hora = fecha.is_a?(String) ? Time.parse(fecha) : fecha
  end

  def obtener_fecha_hora
    @fecha_hora
  end
end
