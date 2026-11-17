require 'spec_helper'
require_relative '../../dominio/interacciones'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/visualizacion'
require_relative '../../dominio/errores'

describe Interacciones do
  let(:repositorio_visualizaciones) { instance_double('RepositorioVisualizaciones') }
  let(:repositorio_calificaciones) { instance_double('RepositorioCalificaciones') }
  let(:interacciones) do
    described_class.new(repositorio_visualizaciones, repositorio_calificaciones)
  end

  let(:usuario) { Usuario.new('juan@test.com', 'Juan', '1001', '@juan') }
  let(:pelicula) { Pelicula.new('P1', 'Inception', 'Acción', 2010) }
  let(:visualizacion) { Visualizacion.new(usuario, pelicula) }

  describe '#registrar_calificacion' do
    it 'registra y guarda una calificacion exitosamente' do
      allow(repositorio_visualizaciones).to receive(:buscar_visualizacion_usuario_codigo)
        .with(usuario, 'P1').and_return(visualizacion)
      allow(repositorio_calificaciones).to receive(:buscar_por_visualizacion)
        .with(visualizacion).and_return(nil)
      allow(repositorio_calificaciones).to receive(:save)

      calificacion = interacciones.registrar_calificacion(usuario, 'P1', 5)

      expect(calificacion.puntaje).to eq(5)
      expect(calificacion.visualizacion).to eq(visualizacion)
      expect(repositorio_calificaciones).to have_received(:save).with(calificacion)
    end

    it 'lanza VisualizacionInexistenteError si el usuario no vio el contenido' do
      allow(repositorio_visualizaciones).to receive(:buscar_visualizacion_usuario_codigo)
        .with(usuario, 'P1').and_return(nil)

      expect do
        interacciones.registrar_calificacion(usuario, 'P1', 5)
      end.to raise_error(VisualizacionInexistenteError)
    end

    it 'lanza CalificacionExistenteError si ya existe una calificacion para esa visualizacion' do
      allow(repositorio_visualizaciones).to receive(:buscar_visualizacion_usuario_codigo)
        .with(usuario, 'P1').and_return(visualizacion)
      calificacion_previa = double('Calificacion')
      allow(repositorio_calificaciones).to receive(:buscar_por_visualizacion)
        .with(visualizacion).and_return(calificacion_previa)

      expect do
        interacciones.registrar_calificacion(usuario, 'P1', 5)
      end.to raise_error(CalificacionExistenteError)
    end
  end

  describe '#reset' do
    it 'elimina todas las calificaciones y visualizaciones' do
      expect(repositorio_calificaciones).to receive(:delete_all)
      expect(repositorio_visualizaciones).to receive(:delete_all)

      interacciones.reset
    end
  end
end
