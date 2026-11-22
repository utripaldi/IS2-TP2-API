require 'spec_helper'
require 'faraday'
require_relative '../../proveedores/proveedor_omdb_api'

describe ProveedorOmdbApi do
  let(:http_client) { instance_double(Faraday::Connection) }
  let(:url) { 'https://fake-omdb.com/' }
  let(:api_key) { 'fake_key' }
  let(:proveedor) { described_class.new(api_key, url, http_client) }

  def fake_response(status, body)
    Struct.new(:status, :body).new(status, body)
  end

  it 'devuelve DetallesOmdb cuando la API responde 200 con Response True' do
    body = {
      Response: 'True',
      Director: 'Bong Joon Ho',
      Actors: 'Song Kang-ho, Lee Sun-kyun',
      Plot: 'Una familia pobre se infiltra...'
    }.to_json
    allow(http_client).to receive(:get).with(url, { apikey: api_key, t: 'Parasite' })
                                       .and_return(fake_response(200, body))

    detalles = proveedor.obtener_detalles('Parasite')
    expect(detalles).to be_a(DetallesOmdb)
    expect(detalles.director).to eq('Bong Joon Ho')
    expect(detalles.actores).to eq('Song Kang-ho, Lee Sun-kyun')
    expect(detalles.sinopsis).to eq('Una familia pobre se infiltra...')
  end

  it 'devuelve nil cuando OMDB responde Response False de pelicula no encontrada' do
    body = { Response: 'False', Error: 'Movie not found!' }.to_json
    allow(http_client).to receive(:get).with(url, { apikey: api_key, t: 'Inexistente' })
                                       .and_return(fake_response(200, body))

    expect(proveedor.obtener_detalles('Inexistente')).to be_nil
  end

  it 'devuelve nil si el status HTTP no es 200' do
    allow(http_client).to receive(:get).with(url, { apikey: api_key, t: 'Inception' })
                                       .and_return(fake_response(500, 'Server Error'))

    expect(proveedor.obtener_detalles('Inception')).to be_nil
  end

  it 'devuelve nil si ocurre un error de conexion o timeout' do
    allow(http_client).to receive(:get).with(url, { apikey: api_key, t: 'Inception' })
                                       .and_raise(Faraday::ConnectionFailed, 'Timeout')

    expect(proveedor.obtener_detalles('Inception')).to be_nil
  end

  it 'devuelve nil si los datos devueltos por OMDB son invalidos' do
    body = { Response: 'True', Director: '', Actors: 'Alguien', Plot: 'Trama' }.to_json
    allow(http_client).to receive(:get).with(url, { apikey: api_key, t: 'Invalida' })
                                       .and_return(fake_response(200, body))

    expect(proveedor.obtener_detalles('Invalida')).to be_nil
  end
end

