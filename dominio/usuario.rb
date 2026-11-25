require_relative './errores'

class Usuario
  EMAIL_REGEX = /\A[\w.+-]+@[\w-]+(\.[\w-]+)+\z/

  attr_reader :email, :nombre, :chat_id, :username, :updated_on, :created_on
  attr_accessor :id

  def initialize(email, nombre, chat_id, username, id = nil)
    @email = email
    @nombre = nombre
    @chat_id = chat_id
    @username = username
    @id = id

    validar_parametros
  end

  def mismo_email?(otro)
    !otro.nil? && email == otro.email
  end

  private

  def validar_email(email)
    raise EmailInvalidoError unless !email.nil? && email =~ EMAIL_REGEX
  end

  def validar_nombre(nombre)
    raise DatoInvalidoError unless !nombre.nil? && !nombre.strip.empty?
  end

  def validar_chat_id(chat_id)
    raise DatoInvalidoError unless !chat_id.nil? && !chat_id.strip.empty?
  end

  def validar_username(username)
    raise DatoInvalidoError unless !username.nil? && !username.strip.empty?
  end

  def validar_parametros
    validar_email(@email)
    validar_nombre(@nombre)
    validar_chat_id(@chat_id)
    validar_username(@username)
  end
end
