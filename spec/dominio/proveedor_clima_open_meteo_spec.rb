require 'spec_helper'
require 'faraday'
require_relative '../../dominio/proveedor_clima_open_meteo'

describe ProveedorClimaOpenMeteo do
  let(:http_client) { instance_double(Faraday::Connection) }
  let(:url) { 'https://fake-meteo.com/v1/forecast' }
  let(:proveedor) { described_class.new(url, http_client) }

  def fake_response(status, body)
    Struct.new(:status, :body).new(status, body)
  end

  it 'obtiene pronostico y devuelve instancia de Pronostico cuando la API responde 200' do
    body = { daily: { precipitation_probability_max: [10, 80, 20] } }.to_json
    allow(http_client).to receive(:get).with(url, described_class::PARAMS_POR_DEFECTO)
                                       .and_return(fake_response(200, body))

    pronostico = proveedor.obtener_pronostico
    expect(pronostico).to be_a(Pronostico)
    expect(pronostico.despejado?).to be true
    expect(pronostico.situacion).to eq(:despejado)
  end

  it 'determina correctamente lluvia de tres dias segun la respuesta de Open-Meteo' do
    body = { daily: { precipitation_probability_max: [90, 85, 70] } }.to_json
    allow(http_client).to receive(:get).with(url, described_class::PARAMS_POR_DEFECTO)
                                       .and_return(fake_response(200, body))

    pronostico = proveedor.obtener_pronostico
    expect(pronostico.lluvia_tres_dias?).to be true
    expect(pronostico.tipo_recomendado).to eq(Serie)
  end

  it 'devuelve pronostico despejado si el status de la API no es 200' do
    allow(http_client).to receive(:get).with(url, described_class::PARAMS_POR_DEFECTO)
                                       .and_return(fake_response(500, 'Server Error'))

    pronostico = proveedor.obtener_pronostico
    expect(pronostico.despejado?).to be true
  end

  it 'devuelve pronostico despejado si el cuerpo no contiene los datos esperados' do
    allow(http_client).to receive(:get).with(url, described_class::PARAMS_POR_DEFECTO)
                                       .and_return(fake_response(200, '{}'))

    pronostico = proveedor.obtener_pronostico
    expect(pronostico.despejado?).to be true
  end

  it 'devuelve pronostico despejado si ocurre un error de conexion' do
    allow(http_client).to receive(:get).with(url, described_class::PARAMS_POR_DEFECTO)
                                       .and_raise(Faraday::ConnectionFailed, 'Timeout')

    pronostico = proveedor.obtener_pronostico
    expect(pronostico.despejado?).to be true
  end
end
