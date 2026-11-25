require 'spec_helper'
require_relative '../../dominio/visualizacion'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/errores'

describe Visualizacion do
  let(:usuario) { Usuario.new('carlos@test.com', 'Carlos', '123456', '@carlos') }
  let(:contenido) { Pelicula.new('P1', 'Inception', 'Ficción', 2010) }

  it 'deberia crear una visualizacion con usuario y contenido' do
    visualizacion = Visualizacion.new(usuario, contenido)

    expect(visualizacion.usuario).to eq(usuario)
    expect(visualizacion.contenido).to eq(contenido)
  end

  it 'deberia lanzar DatoInvalidoError si el usuario es nulo' do
    expect { Visualizacion.new(nil, contenido) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si el contenido es nulo' do
    expect { Visualizacion.new(usuario, nil) }.to raise_error(DatoInvalidoError)
  end

  describe '#contenido?' do
    it 'es true si el codigo coincide con el del contenido visualizado' do
      expect(Visualizacion.new(usuario, contenido).contenido?('P1')).to be true
    end

    it 'es false si el codigo no coincide' do
      expect(Visualizacion.new(usuario, contenido).contenido?('P2')).to be false
    end
  end

  describe '#pertenece_a?' do
    it 'es true si el usuario tiene el mismo email' do
      otro = Usuario.new('carlos@test.com', 'Otro Carlos', '654321', '@otro_carlos')

      expect(Visualizacion.new(usuario, contenido).pertenece_a?(otro)).to be true
    end

    it 'es false si el email es distinto' do
      otro = Usuario.new('otro@test.com', 'Otro', '654321', '@otro')

      expect(Visualizacion.new(usuario, contenido).pertenece_a?(otro)).to be false
    end
  end
end
