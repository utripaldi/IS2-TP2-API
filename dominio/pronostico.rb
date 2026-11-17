require_relative './pelicula'
require_relative './miniserie'
require_relative './serie'

class Pronostico
  UMBRAL_LLUVIA = 70

  def initialize(prob_lluvia_hoy, prob_lluvia_manana, prob_lluvia_pasado)
    @prob_lluvia_hoy = prob_lluvia_hoy.to_i
    @prob_lluvia_manana = prob_lluvia_manana.to_i
    @prob_lluvia_pasado = prob_lluvia_pasado.to_i
  end

  def lluvia_tres_dias?
    llueve_hoy? && llueve_manana? && llueve_pasado_manana?
  end

  def lluvia_dos_dias?
    llueve_hoy? && llueve_manana? && !llueve_pasado_manana?
  end

  def solo_llueve_hoy?
    llueve_hoy? && !llueve_manana?
  end

  def despejado?
    !llueve_hoy?
  end

  def situacion
    if lluvia_tres_dias?
      :lluvia_3_dias
    elsif lluvia_dos_dias?
      :lluvia_2_dias
    elsif solo_llueve_hoy?
      :lluvia_hoy
    else
      :despejado
    end
  end

  def tipo_recomendado
    if lluvia_tres_dias?
      Serie
    elsif lluvia_dos_dias?
      Miniserie
    else
      Pelicula
    end
  end

  private

  def llueve?(probabilidad)
    probabilidad >= UMBRAL_LLUVIA
  end

  def llueve_hoy?
    llueve?(@prob_lluvia_hoy)
  end

  def llueve_manana?
    llueve?(@prob_lluvia_manana)
  end

  def llueve_pasado_manana?
    llueve?(@prob_lluvia_pasado)
  end
end
