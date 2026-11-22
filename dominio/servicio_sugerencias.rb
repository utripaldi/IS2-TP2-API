require_relative './errores'
require_relative './sugerencias_likes'
require_relative './sugerencias_clima'
require_relative './sugerencias_detallada'
require_relative '../proveedores/proveedor_clima_open_meteo'
require_relative '../proveedores/proveedor_omdb_api'

class ServicioSugerencias
  LIMITE_SUGERENCIAS = 5

  attr_reader :sugerencias_likes, :sugerencias_clima, :sugerencias_detallada,
              :proveedor_clima, :proveedor_omdb, :algoritmos_sugerencias

  def initialize(repositorio_usuarios, catalogo, interacciones,
                 proveedor_clima, proveedor_omdb)
    @repositorio_usuarios = repositorio_usuarios
    @catalogo = catalogo
    @interacciones = interacciones
    @proveedor_clima = proveedor_clima
    @proveedor_omdb = proveedor_omdb
    configurar_algoritmos(proveedor_clima, proveedor_omdb)
    @algoritmo_forzado = nil
  end

  def obtener_sugerencias(email)
    usuario = @repositorio_usuarios.buscar_por_email(email)
    raise UsuarioInexistenteError if usuario.nil?

    algoritmos_sugerencias_ordenados.each do |algoritmo|
      sugerencias = algoritmo.sugerir(usuario, LIMITE_SUGERENCIAS)
      return sugerencias if sugerencias.any?
    end
    []
  end

  def forzar_algoritmo(algoritmo)
    @algoritmo_forzado = algoritmo
  end

  def forzar_clima(proveedor_clima)
    @proveedor_clima = proveedor_clima
    @sugerencias_clima.proveedor_clima = proveedor_clima
  end

  def forzar_omdb(proveedor_omdb)
    @proveedor_omdb = proveedor_omdb
    @sugerencias_detallada.proveedor_omdb = proveedor_omdb
  end

  def reset
    @algoritmo_forzado = nil
    @proveedor_clima = ProveedorClimaOpenMeteo.new
    @proveedor_omdb = ProveedorOmdbApi.new(Configuration.omdb_api_key)
  end

  private

  def configurar_algoritmos(proveedor_clima, proveedor_omdb)
    repo_vis = @interacciones.visualizaciones
    @sugerencias_likes = SugerenciasLikes.new(@catalogo, repo_vis, @interacciones)
    @sugerencias_clima = SugerenciasClima.new(@catalogo, repo_vis, proveedor_clima)
    @sugerencias_detallada = SugerenciasDetallada.new(@catalogo, repo_vis, proveedor_omdb)
    @algoritmos_sugerencias = {
      'likes' => @sugerencias_likes,
      'clima' => @sugerencias_clima,
      'detallada' => @sugerencias_detallada
    }
  end

  def algoritmos_sugerencias_ordenados
    return @algoritmos_sugerencias.values.shuffle unless @algoritmo_forzado

    [@algoritmos_sugerencias.fetch(@algoritmo_forzado)]
  end
end
