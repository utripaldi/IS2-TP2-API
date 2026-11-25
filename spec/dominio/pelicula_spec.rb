require 'spec_helper'
require_relative '../../dominio/calificacion'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/visualizacion'
require_relative '../../dominio/errores'

describe Pelicula do
  let(:codigo) { 'P1' }
  let(:titulo) { 'Inception' }
  let(:genero) { 'Sci-Fi' }
  let(:anio) { 2010 }

  it 'deberia tener un codigo, titulo, genero y anio' do
    pelicula = Pelicula.new(codigo, titulo, genero, anio)
    expect(pelicula.codigo).to eq(codigo)
    expect(pelicula.titulo).to eq(titulo)
    expect(pelicula.genero).to eq(genero)
    expect(pelicula.anio).to eq(anio)
  end

  it 'deberia lanzar un error si el codigo es nulo' do
    expect { Pelicula.new(nil, titulo, genero, anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar un error si el titulo es nulo' do
    expect { Pelicula.new(codigo, nil, genero, anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar un error si el genero es nulo' do
    expect { Pelicula.new(codigo, titulo, nil, anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar un error si el anio es nulo' do
    expect { Pelicula.new(codigo, titulo, genero, nil) }.to raise_error(DatoInvalidoError)
  end

  def crear_calificacion(cod_contenido, puntaje)
    contenido = double('Contenido', codigo: cod_contenido)
    usuario = double('Usuario', email: 'u@test.com')
    visualizacion = Visualizacion.new(usuario, contenido)
    Calificacion.new(visualizacion, puntaje)
  end

  describe '#usuario_dio_like?' do
    let(:pelicula) { described_class.new(codigo, titulo, genero, anio) }

    it 'es true si el usuario tiene una calificacion de 4 o 5 para esta pelicula' do
      calificacion_cuatro = crear_calificacion(codigo, 4)
      calificacion_cinco = crear_calificacion(codigo, 5)

      expect(pelicula.usuario_dio_like?([calificacion_cuatro])).to be true
      expect(pelicula.usuario_dio_like?([calificacion_cinco])).to be true
    end

    it 'ignora calificaciones pertenecientes a otras peliculas o contenidos' do
      calificacion_otra = crear_calificacion('OTRO_CODIGO', 5)

      expect(pelicula.usuario_dio_like?([calificacion_otra])).to be false
    end

    it 'es false si el usuario tiene una calificacion menor a 4' do
      calificacion_tres = crear_calificacion(codigo, 3)

      expect(pelicula.usuario_dio_like?([calificacion_tres])).to be false
    end

    it 'es false si el usuario no tiene calificaciones para la pelicula' do
      expect(pelicula.usuario_dio_like?([])).to be false
    end
  end

  describe '#usuario_dio_dislike?' do
    let(:pelicula) { described_class.new(codigo, titulo, genero, anio) }

    it 'es true si el usuario tiene una calificacion de 1 o 2 para esta pelicula' do
      calificacion_uno = crear_calificacion(codigo, 1)
      calificacion_dos = crear_calificacion(codigo, 2)

      expect(pelicula.usuario_dio_dislike?([calificacion_uno])).to be true
      expect(pelicula.usuario_dio_dislike?([calificacion_dos])).to be true
    end

    it 'ignora calificaciones pertenecientes a otras peliculas o contenidos' do
      calificacion_otra = crear_calificacion('OTRO_CODIGO', 1)

      expect(pelicula.usuario_dio_dislike?([calificacion_otra])).to be false
    end

    it 'es false si el usuario tiene una calificacion mayor a 2' do
      calificacion_tres = crear_calificacion(codigo, 3)

      expect(pelicula.usuario_dio_dislike?([calificacion_tres])).to be false
    end

    it 'es false si el usuario no tiene calificaciones para la pelicula' do
      expect(pelicula.usuario_dio_dislike?([])).to be false
    end
  end

  describe '#totalmente_visualizada_por?' do
    let(:pelicula) { described_class.new(codigo, titulo, genero, anio) }

    it 'es true si los codigos vistos contienen el codigo de la pelicula' do
      expect(pelicula.totalmente_visualizada_por?(%w[P1 P2])).to be true
    end

    it 'es false si los codigos vistos no contienen el codigo de la pelicula' do
      expect(pelicula.totalmente_visualizada_por?(%w[P2 P3])).to be false
    end
  end

  describe '#contiene?' do
    let(:pelicula) { described_class.new(codigo, titulo, genero, anio) }

    it 'es true si el codigo es el de la pelicula' do
      expect(pelicula.contiene?('P1')).to be true
    end

    it 'es false si el codigo no es el de la pelicula' do
      expect(pelicula.contiene?('P2')).to be false
    end
  end

  describe '#detalle' do
    let(:pelicula) { described_class.new(codigo, titulo, genero, anio) }

    it 'devuelve el detalle de la pelicula' do
      detalle = pelicula.detalle('P1')

      expect(detalle.titulo).to eq('Inception')
      expect(detalle.descripcion).to eq('Inception')
    end
  end
end
