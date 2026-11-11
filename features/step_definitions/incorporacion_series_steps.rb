SERIE_EXISTENTE = {
  temporada: 1,
  titulo: 'Stranger Things',
  genero: 'Ficcion',
  anio: 2016
}.freeze

def valor_fila(fila, nombre)
  clave = fila.keys.find { |encabezado| encabezado.casecmp?(nombre) }
  fila[clave] if clave
end

def datos_capitulo_serie(fila)
  {
    codigo_serie: valor_fila(fila, 'Codigo Serie'),
    codigo_capitulo: valor_fila(fila, 'Codigo Capítulo'),
    numero: valor_fila(fila, 'Número'),
    temporada: valor_fila(fila, 'Temporada'),
    titulo: valor_fila(fila, 'Título Serie'),
    genero: valor_fila(fila, 'Género'),
    anio: valor_fila(fila, 'Año')
  }.compact
end

def incorporar_series(capitulos)
  post '/series', capitulos.to_json, { 'CONTENT_TYPE' => 'application/json' }
  last_response.status
end

def incorporar_capitulos_series(tabla)
  capitulos = tabla.hashes.map { |fila| datos_capitulo_serie(fila) }
  @status_incorporacion = incorporar_series(capitulos)
end

def buscar_serie(codigo)
  RepositorioSeries.new.buscar_por_codigo(codigo)
end

def buscar_capitulo_serie(codigo)
  RepositorioCapitulos.new.buscar_por_codigo(codigo)
end

def guardar_serie_con_capitulos(codigo, codigos_capitulos = ['EP_EXISTENTE'])
  serie = Serie.new(
    codigo,
    SERIE_EXISTENTE[:titulo],
    SERIE_EXISTENTE[:genero],
    SERIE_EXISTENTE[:anio]
  )

  codigos_capitulos.each_with_index do |codigo_capitulo, indice|
    capitulo = Capitulo.new(codigo_capitulo, codigo, indice + 1, SERIE_EXISTENTE[:temporada])
    serie.agregar_capitulo(capitulo)
  end

  RepositorioSeries.new.save(serie)
end

Dado(/^que la serie con codigo\s*"?([^"]*?)"?\s*no existe en el catálogo$/) do |codigo|
  expect(buscar_serie(codigo)).to be_nil if codigo && !codigo.strip.empty?
end

Dado('que existe la serie {string} en el catálogo') do |codigo|
  guardar_serie_con_capitulos(codigo)
end

Dado('el capítulo con codigo {string} no existe') do |codigo_capitulo|
  expect(buscar_capitulo_serie(codigo_capitulo)).to be_nil
end

Dado(
  'que ya existe el capítulo con codigo {string} en la serie {string}'
) do |codigo_capitulo, codigo_serie|
  guardar_serie_con_capitulos(codigo_serie, [codigo_capitulo])
end

Dado('que no existen las series {string} y {string}') do |primer_codigo, segundo_codigo|
  expect(buscar_serie(primer_codigo)).to be_nil
  expect(buscar_serie(segundo_codigo)).to be_nil
end

Dado(
  'que existe la serie {string} con los capítulos {string} y {string}'
) do |codigo_serie, primer_capitulo, segundo_capitulo|
  guardar_serie_con_capitulos(codigo_serie, [primer_capitulo, segundo_capitulo])
end

Cuando('se registra varios capítulos y varias series con los siguientes datos:') do |tabla|
  incorporar_capitulos_series(tabla)
end

Cuando('se registra un capítulo de serie con los siguientes datos:') do |tabla|
  incorporar_capitulos_series(tabla)
end

Cuando('se intenta registrar un capítulo de serie con el codigo {string}') do |codigo_capitulo|
  @status_incorporacion = incorporar_series([{
                                              codigo_serie: 'S1',
                                              codigo_capitulo: codigo_capitulo,
                                              numero: 1,
                                              temporada: 1
                                            }])
end

Entonces(
  'se crea el capítulo {string} con codigo {string} asociado a la temporada {string} ' \
  'para la serie con codigo {string}, titulo {string}, genero {string} y año {string}'
) do |*args|
  numero, codigo_capitulo, temporada, codigo_serie, titulo, genero, anio = args
  expect(@status_incorporacion).to eq(201)
  serie = buscar_serie(codigo_serie)
  expect(serie).not_to be_nil
  expect(serie.titulo).to eq(titulo)
  expect(serie.genero).to eq(genero)
  expect(serie.anio).to eq(anio.to_i)
  capitulo = buscar_capitulo_serie(codigo_capitulo)
  expect(capitulo).not_to be_nil
  expect(capitulo.codigo_serie).to eq(codigo_serie)
  expect(capitulo.numero).to eq(numero.to_i)
  expect(capitulo.temporada).to eq(temporada.to_i)
end

Entonces(
  'se crea el capítulo {string} con codigo {string} asociado a la temporada {string} ' \
  'para la serie con codigo {string}'
) do |numero, codigo_capitulo, temporada, codigo_serie|
  expect(@status_incorporacion).to eq(201)
  serie = buscar_serie(codigo_serie)
  expect(serie).not_to be_nil
  capitulo = buscar_capitulo_serie(codigo_capitulo)
  expect(capitulo).not_to be_nil
  expect(capitulo.codigo_serie).to eq(codigo_serie)
  expect(capitulo.numero).to eq(numero.to_i)
  expect(capitulo.temporada).to eq(temporada.to_i)
end

Entonces('el sistema crea la serie {string} con {string} capítulos') do |codigo, cantidad|
  expect(@status_incorporacion).to eq(201)
  serie = buscar_serie(codigo)
  expect(serie).not_to be_nil
  expect(serie.capitulos.size).to eq(cantidad.to_i)
end
