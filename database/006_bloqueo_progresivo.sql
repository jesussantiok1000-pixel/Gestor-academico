-- Bloqueo de cuentas menos abusable. El control fino (5 fallos de la misma IP contra la misma
-- cuenta, 15 minutos) lo hace la aplicación; este umbral de la base solo frena ataques repartidos
-- entre muchas IP, por eso sube de 5 a 15 fallos consecutivos. Así un tercero ya no puede dejar
-- sin acceso a una cuenta ajena con cinco intentos.
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_registrar_intento$$
CREATE PROCEDURE sp_registrar_intento(IN p_usuario_id INT UNSIGNED, IN p_exito TINYINT, IN p_ip VARCHAR(45))
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  IF p_exito THEN
    UPDATE usuarios SET intentos_fallidos = 0, bloqueado_hasta = NULL, ultimo_acceso = UTC_TIMESTAMP()
    WHERE id = p_usuario_id;
    CALL sp_auditar(p_usuario_id, 'INICIAR_SESION', 'usuarios', p_usuario_id, JSON_OBJECT('ip', p_ip));
  ELSE
    UPDATE usuarios
    SET bloqueado_hasta = IF(intentos_fallidos + 1 >= 15, UTC_TIMESTAMP() + INTERVAL 15 MINUTE, bloqueado_hasta),
        intentos_fallidos = IF(intentos_fallidos + 1 >= 15, 0, intentos_fallidos + 1)
    WHERE id = p_usuario_id;
    CALL sp_auditar(NULL, 'ACCESO_FALLIDO', 'usuarios', p_usuario_id, JSON_OBJECT('ip', p_ip));
  END IF;
  COMMIT;
END$$

DELIMITER ;
