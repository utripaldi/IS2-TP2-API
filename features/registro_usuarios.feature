# language: es
Característica: Registro de usuario en el bot de Telegram

Como usuario
Quiero registrarme con mi mail
Para acceder a las funcionalidades del bot desde Telegram
	
	@wip
	Escenario: R1 - Registro exitoso con datos válidos
		Dado que no hay ningun usuario registrado en el sistema
		Cuando solicita registrarse proporcionando el mail "carlos@netflix.com" y el nombre "Carlos"
		Entonces el sistema guarda al usuario "Carlos" asociado al mail "carlos@netflix.com"

	@wip
	Escenario: R2 - Intento de registro con formato de mail inválido
		Dado que no hay ningun usuario registrado en el sistema
		Cuando solicita registrarse proporcionando el mail "laura.mail.com" y el nombre "Laura"
		Entonces el sistema no permite registrarse

	@wip
	Escenario: R3 - Intento de registro con un mail previamente registrado
		Dado que ya existe un usuario registrado con el mail "carlos@netflix.com"
		Cuando un usuario intenta registrarse usando el mail "carlos@netflix.com"
		Entonces el sistema no permite registrarse