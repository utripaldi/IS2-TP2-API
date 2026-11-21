MINISERIE_EXISTENTE = {
  titulo: 'Chernobyl',
  genero: 'Drama',
  anio: 2019
}.freeze

def datos_capitulo(fila)
  {
    codigo_miniserie: fila['Codigo Miniserie'],
    codigo_capitulo: fila['Codigo Capítulo'],
    numero: fila['Número'],
    titulo: fila['Título Miniserie'],
    genero: fila['Género'],
    anio: fila['Año']
  }.compact
end

def incorporar_miniseries(capitulos)
  post '/miniseries', capitulos.to_json, { 'CONTENT_TYPE' => 'application/json' }
  last_response.status
end

def buscar_miniserie(codigo)
  RepositorioMiniseries.new.buscar_por_codigo(codigo)
end

def buscar_capitulo(codigo)
  RepositorioCapitulos.new.buscar_por_codigo(codigo)
end

def guardar_miniserie_con_capitulo(cod_miniserie, datos_miniserie, datos_capitulo)
  miniserie = Miniserie.new(
    cod_miniserie,
    datos_miniserie[:titulo],
    datos_miniserie[:genero],
    datos_miniserie[:anio]
  )
  capitulo = Capitulo.new(datos_capitulo[:codigo], datos_capitulo[:numero])
  miniserie.agregar_capitulo(capitulo, ProveedorFechaHoraReal.new.obtener_fecha_hora)

  RepositorioMiniseries.new.save(miniserie)
end

Dado(/^que la miniserie con codigo\s*"?([^"]*?)"?\s*no existe en el catálogo$/) do |codigo|
  expect(buscar_miniserie(codigo)).to be_nil if codigo && !codigo.strip.empty?
end

Dado('que existe la miniserie {string} registrada en el catálogo') do |codigo|
  guardar_miniserie_con_capitulo(
    codigo,
    MINISERIE_EXISTENTE,
    { codigo: 'EP1_EXISTENTE', numero: 1 }
  )
end

Dado('el capítulo {string} no está registrado') do |codigo|
  expect(buscar_capitulo(codigo)).to be_nil
end

Dado('que ya existe el capítulo con codigo {string} en la miniserie {string}') do |cod_cap, cod_ms|
  guardar_miniserie_con_capitulo(
    cod_ms,
    MINISERIE_EXISTENTE,
    { codigo: cod_cap, numero: 1 }
  )
end

Dado('que ya existe el capítulo con codigo {string}') do |cod_cap|
  guardar_miniserie_con_capitulo(
    'MS_AUX',
    MINISERIE_EXISTENTE,
    { codigo: cod_cap, numero: 1 }
  )
end

Dado(
  'que no existen los codigos de miniserie {string} y {string}'
) do |primer_codigo, segundo_codigo|
  expect(buscar_miniserie(primer_codigo)).to be_nil
  expect(buscar_miniserie(segundo_codigo)).to be_nil
end

Cuando('se registra un capítulo con los siguientes datos:') do |tabla|
  capitulos = tabla.hashes.map { |fila| datos_capitulo(fila) }
  @status_incorporacion = incorporar_miniseries(capitulos)
end

Cuando(
  'se ingresa el capítulo {string} con codigo {string} para la miniserie {string}'
) do |numero, codigo_capitulo, codigo_miniserie|
  payload = [{
    codigo_miniserie: codigo_miniserie,
    codigo_capitulo: codigo_capitulo,
    numero: numero.to_i
  }]
  @status_incorporacion = incorporar_miniseries(payload)
end

Cuando(
  'se intenta registrar un capítulo con el codigo {string} en la miniserie {string}'
) do |codigo_capitulo, codigo_miniserie|
  payload = [{
    codigo_miniserie: codigo_miniserie,
    codigo_capitulo: codigo_capitulo,
    numero: 1
  }]
  @status_incorporacion = incorporar_miniseries(payload)
end

Cuando('se intenta registrar un capítulo con el codigo {string}') do |codigo_capitulo|
  payload = [{
    codigo_miniserie: 'MS1',
    codigo_capitulo: codigo_capitulo,
    numero: 1
  }]
  @status_incorporacion = incorporar_miniseries(payload)
end

Cuando(
  'se registra varios capítulos y varias miniseries con los siguientes datos:'
) do |tabla|
  capitulos = tabla.hashes.map { |fila| datos_capitulo(fila) }
  @status_incorporacion = incorporar_miniseries(capitulos)
end

Entonces(
  'se crea el capítulo {string} con codigo {string} para la miniserie con codigo {string}, ' \
  'titulo {string}, genero {string} y año {string}'
) do |*args|
  numero, cod_cap, cod_ms, titulo, genero, anio = args
  expect(@status_incorporacion).to eq(201)
  miniserie = buscar_miniserie(cod_ms)
  expect(miniserie).not_to be_nil
  expect(miniserie.titulo).to eq(titulo)
  expect(miniserie.genero).to eq(genero)
  expect(miniserie.anio).to eq(anio.to_i)
  capitulo = buscar_capitulo(cod_cap)
  expect(capitulo).not_to be_nil
  expect(capitulo.numero).to eq(numero.to_i)
end

Entonces(
  'se crea el capítulo {string} con codigo {string} para la miniserie con codigo {string}'
) do |numero, cod_cap, cod_ms|
  expect(@status_incorporacion).to eq(201)
  miniserie = buscar_miniserie(cod_ms)
  expect(miniserie).not_to be_nil
  capitulo = buscar_capitulo(cod_cap)
  expect(capitulo).not_to be_nil
  expect(capitulo.numero).to eq(numero.to_i)
end

Entonces(
  'el sistema crea la miniserie {string} con {string} capítulos'
) do |cod_ms, cantidad_capitulos|
  expect(@status_incorporacion).to eq(201)
  miniserie = buscar_miniserie(cod_ms)
  expect(miniserie).not_to be_nil
  expect(miniserie.capitulos.size).to eq(cantidad_capitulos.to_i)
end

Entonces(
  'el sistema solo crea la miniserie {string} con {string} capítulos'
) do |cod_ms, cantidad_capitulos|
  expect(@status_incorporacion).to be_between(200, 299)
  miniserie = buscar_miniserie(cod_ms)
  expect(miniserie).not_to be_nil
  expect(miniserie.capitulos.size).to eq(cantidad_capitulos.to_i)
end

Entonces('el sistema rechaza la incorporación del capitulo de la miniserie') do
  expect(@status_incorporacion).to be_between(400, 499)
end
