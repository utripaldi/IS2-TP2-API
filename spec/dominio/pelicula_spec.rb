require 'spec_helper'
require_relative '../../dominio/pelicula'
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

  describe '#usuario_dio_like?' do
    let(:pelicula) { described_class.new(codigo, titulo, genero, anio) }

    def crear_calificacion_mock(cod_contenido, es_like)
      contenido = double('Contenido', codigo: cod_contenido)
      visualizacion = double('Visualizacion', contenido: contenido)
      double('Calificacion', visualizacion: visualizacion, like?: es_like)
    end

    it 'es true si el usuario tiene una calificacion de 4 o 5 para esta pelicula' do
      calificacion_cuatro = crear_calificacion_mock('P1', true)
      calificacion_cinco = crear_calificacion_mock('P1', true)

      expect(pelicula.usuario_dio_like?([calificacion_cuatro])).to be true
      expect(pelicula.usuario_dio_like?([calificacion_cinco])).to be true
    end

    it 'ignora calificaciones pertenecientes a otras peliculas o contenidos' do
      calificacion_otra = crear_calificacion_mock('OTRO_CODIGO', true)

      expect(pelicula.usuario_dio_like?([calificacion_otra])).to be false
    end

    it 'es false si el usuario tiene una calificacion menor a 4' do
      calificacion_tres = crear_calificacion_mock('P1', false)

      expect(pelicula.usuario_dio_like?([calificacion_tres])).to be false
    end

    it 'es false si el usuario no tiene calificaciones para la pelicula' do
      expect(pelicula.usuario_dio_like?([])).to be false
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
