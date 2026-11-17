require 'spec_helper'
require_relative '../../dominio/pronostico'

describe Pronostico do
  describe 'evaluacion de probabilidad con umbral del 70%' do
    it 'considera dia despejado si la probabilidad es 69%' do
      pronostico = described_class.new(69, 0, 0)
      expect(pronostico.despejado?).to be true
      expect(pronostico.situacion).to eq(:despejado)
    end

    it 'considera lluvia si la probabilidad es exactamente 70%' do
      pronostico = described_class.new(70, 0, 0)
      expect(pronostico.solo_llueve_hoy?).to be true
      expect(pronostico.situacion).to eq(:lluvia_hoy)
    end

    it 'considera lluvia si la probabilidad supera el 70%' do
      pronostico = described_class.new(85, 0, 0)
      expect(pronostico.solo_llueve_hoy?).to be true
      expect(pronostico.situacion).to eq(:lluvia_hoy)
    end
  end

  describe 'determinacion de situaciones climaticas y tipo recomendado' do
    it 'detecta lluvia de 3 dias y recomienda Serie' do
      pronostico = described_class.new(70, 80, 90)
      expect(pronostico.lluvia_tres_dias?).to be true
      expect(pronostico.situacion).to eq(:lluvia_3_dias)
      expect(pronostico.tipo_recomendado).to eq(Serie)
    end

    it 'detecta lluvia de 2 dias y recomienda Miniserie' do
      pronostico = described_class.new(75, 70, 20)
      expect(pronostico.lluvia_dos_dias?).to be true
      expect(pronostico.situacion).to eq(:lluvia_2_dias)
      expect(pronostico.tipo_recomendado).to eq(Miniserie)
    end

    it 'detecta lluvia solo hoy y recomienda Pelicula' do
      pronostico = described_class.new(80, 30, 10)
      expect(pronostico.solo_llueve_hoy?).to be true
      expect(pronostico.situacion).to eq(:lluvia_hoy)
      expect(pronostico.tipo_recomendado).to eq(Pelicula)
    end

    it 'detecta dia despejado cuando no llueve hoy y recomienda Pelicula' do
      pronostico = described_class.new(40, 85, 90)
      expect(pronostico.despejado?).to be true
      expect(pronostico.situacion).to eq(:despejado)
      expect(pronostico.tipo_recomendado).to eq(Pelicula)
    end
  end
end
