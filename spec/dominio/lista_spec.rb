require 'spec_helper'
require_relative '../../dominio/lista'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/serie'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/capitulo'
require_relative '../../dominio/errores'

describe Lista do
  let(:usuario) { Usuario.new('juan@test.com', 'Juan', '1001', '@juan') }
  let(:pelicula) { Pelicula.new('P1', 'Inception', 'Ficción', 2010) }
  let(:serie) { Serie.new('S1', 'Breaking Bad', 'Drama', 2008) }
  let(:miniserie) { Miniserie.new('MS1', 'Chernobyl', 'Drama', 2019) }
  let(:capitulo) { Capitulo.new('CAP1', 1) }

  subject(:lista) { described_class.new(usuario) }

  it 'se inicializa vacía para un usuario' do
    expect(lista.usuario).to eq(usuario)
    expect(lista.contenidos.size).to eq(0)
  end

  it 'lanza DatoInvalidoError si el usuario es nulo' do
    expect { described_class.new(nil) }.to raise_error(DatoInvalidoError)
  end

  it 'permite agregar una película a la lista' do
    resultado = lista.agregar(pelicula)

    expect(resultado).to be true
    expect(lista.contenidos.size).to eq(1)
    expect(lista.contiene?(pelicula)).to be true
  end

  it 'permite agregar una serie y una miniserie a la lista' do
    lista.agregar(serie)
    lista.agregar(miniserie)

    expect(lista.contenidos.size).to eq(2)
    expect(lista.contiene?(serie)).to be true
    expect(lista.contiene?(miniserie)).to be true
  end

  it 'no duplica un contenido si ya se encuentra en la lista' do
    lista.agregar(pelicula)
    resultado = lista.agregar(pelicula)

    expect(resultado).to be false
    expect(lista.contenidos.size).to eq(1)
  end

  it 'no duplica un contenido aunque sea otra instancia con el mismo código' do
    otra_instancia = Pelicula.new('P1', 'Inception', 'Ficción', 2010)
    lista.agregar(pelicula)
    lista.agregar(otra_instancia)

    expect(lista.contenidos.size).to eq(1)
  end

  it 'rechaza agregar un capítulo suelto con DatoInvalidoError' do
    expect { lista.agregar(capitulo) }.to raise_error(DatoInvalidoError)
  end

  it 'rechaza agregar un contenido nulo con DatoInvalidoError' do
    expect { lista.agregar(nil) }.to raise_error(DatoInvalidoError)
  end

  it 'permite agregar hasta 20 contenidos' do
    20.times do |i|
      peli = Pelicula.new("P_#{i}", "Pelicula #{i}", 'Acción', 2020)
      lista.agregar(peli)
    end

    expect(lista.contenidos.size).to eq(20)
  end

  it 'lanza LimiteListaSuperadoError si se intenta agregar más de 20 contenidos' do
    20.times do |i|
      peli = Pelicula.new("P_#{i}", "Pelicula #{i}", 'Acción', 2020)
      lista.agregar(peli)
    end

    peli_extra = Pelicula.new('P_EXTRA', 'Pelicula Extra', 'Acción', 2020)
    expect { lista.agregar(peli_extra) }.to raise_error(LimiteListaSuperadoError)
    expect(lista.contenidos.size).to eq(20)
  end

  it 'devuelve la cantidad de contenidos de la lista' do
    expect(lista.cantidad).to eq(0)
    lista.agregar(pelicula)
    expect(lista.cantidad).to eq(1)
  end

  it 'permite quitar un contenido por título' do
    lista.agregar(pelicula)
    contenido = lista.quitar('Inception')
    expect(contenido).to eq(pelicula)
    expect(lista.contenidos).to be_empty
  end

  it 'quita un contenido por titulo sin distinguir mayusculas' do
    lista.agregar(pelicula)
    contenido = lista.quitar('INCEPTION')
    expect(contenido).to eq(pelicula)
    expect(lista.contenidos).to be_empty
  end

  it 'devuelve nil si el contenido no esta en la lista' do
    expect(lista.quitar('Inception')).to be_nil
    expect(lista.contenidos).to be_empty
  end
end
