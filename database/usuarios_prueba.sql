USE ksa_gym;

DELETE FROM usuarios WHERE usuario IN ('admin','encargado','consulta');

CALL sp_crear_usuario('admin','Admin#2026','Administrador');
CALL sp_crear_usuario('encargado','Encargado#2026','Encargado');
CALL sp_crear_usuario('consulta','Consulta#2026','Consulta');

SELECT usuario, rol FROM usuarios;