require 'date'
require_relative 'proveedor_fecha'

class ProveedorFechaReal < ProveedorFecha
  def hoy
    Date.today
  end
end
