-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 11-12-2026 a las 06:51:20
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `ksa_gym`
--
CREATE DATABASE IF NOT EXISTS `ksa_gym` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `ksa_gym`;

DELIMITER $$
--
-- Procedimientos
--
DROP PROCEDURE IF EXISTS `sp_cifrar_socios`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cifrar_socios` (IN `p_clave` VARCHAR(60))   BEGIN
    DELETE FROM socios_cifrados;
    INSERT INTO socios_cifrados (id_socio, cedula_cifrada, telefono_cifrado, correo_cifrado)
    SELECT id_socio,
           fn_cifrar(cedula, p_clave),
           fn_cifrar(telefono, p_clave),
           fn_cifrar(correo, p_clave)
    FROM socios;
END$$

DROP PROCEDURE IF EXISTS `sp_crear_usuario`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_crear_usuario` (IN `p_usuario` VARCHAR(30), IN `p_clave` VARCHAR(60), IN `p_rol` VARCHAR(15))   BEGIN
    DECLARE v_salt CHAR(32);
    SET v_salt = REPLACE(UUID(), '-', '');
    INSERT INTO usuarios (usuario, salt, clave_hash, rol)
    VALUES (p_usuario, v_salt, SHA2(CONCAT(v_salt, p_clave), 256), p_rol);
END$$

DROP PROCEDURE IF EXISTS `sp_estado_clase`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_estado_clase` (IN `p_id_clase` INT)   BEGIN
    SELECT c.nombre, c.instructor, c.horario, c.cupo,
           COUNT(i.id_inscripcion) AS inscritos,
           c.cupo - COUNT(i.id_inscripcion) AS disponibles
    FROM clases c
    LEFT JOIN inscripciones i ON i.id_clase = c.id_clase
    WHERE c.id_clase = p_id_clase
    GROUP BY c.id_clase;
END$$

DROP PROCEDURE IF EXISTS `sp_registrar_membresia`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registrar_membresia` (IN `p_id_socio` INT, IN `p_tipo` VARCHAR(10), IN `p_metodo` VARCHAR(15), OUT `p_monto` DECIMAL(8,2))   BEGIN
    DECLARE v_dias INT;

    IF NOT EXISTS (SELECT 1 FROM socios WHERE id_socio = p_id_socio) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El socio no existe';
    END IF;

    CASE p_tipo
        WHEN 'Mensual'    THEN SET p_monto = 30.00,  v_dias = 30;
        WHEN 'Trimestral' THEN SET p_monto = 80.00,  v_dias = 90;
        WHEN 'Anual'      THEN SET p_monto = 300.00, v_dias = 365;
        ELSE SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo de membresía no válido';
    END CASE;

    INSERT INTO membresias (id_socio, tipo, fecha_inicio, fecha_fin)
    VALUES (p_id_socio, p_tipo, CURDATE(), DATE_ADD(CURDATE(), INTERVAL v_dias DAY));

    INSERT INTO pagos (id_socio, monto, fecha_pago, metodo)
    VALUES (p_id_socio, p_monto, CURDATE(), p_metodo);
END$$

DROP PROCEDURE IF EXISTS `sp_resumen_asistencia`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_resumen_asistencia` (IN `p_fecha_inicio` DATE, IN `p_fecha_fin` DATE, OUT `p_total_asistencias` INT, OUT `p_total_socios` INT)   BEGIN
    SELECT COUNT(*), COUNT(DISTINCT id_socio)
    INTO p_total_asistencias, p_total_socios
    FROM asistencia
    WHERE DATE(fecha_hora) BETWEEN p_fecha_inicio AND p_fecha_fin;
END$$

DROP PROCEDURE IF EXISTS `sp_sellar_pagos`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_sellar_pagos` ()   BEGIN
    DELETE FROM pagos_hash;
    INSERT INTO pagos_hash (id_pago, hash_pago)
    SELECT id_pago, fn_hash_pago(id_pago) FROM pagos;
END$$

--
-- Funciones
--
DROP FUNCTION IF EXISTS `fn_cifrar`$$
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_cifrar` (`p_texto` VARCHAR(100), `p_clave` VARCHAR(60)) RETURNS VARBINARY(255) DETERMINISTIC BEGIN
    RETURN AES_ENCRYPT(p_texto, SHA2(p_clave, 512));
END$$

DROP FUNCTION IF EXISTS `fn_cupos_disponibles`$$
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_cupos_disponibles` (`p_id_clase` INT) RETURNS INT(11) READS SQL DATA BEGIN
    DECLARE v_cupo INT;
    DECLARE v_inscritos INT;
    SELECT cupo INTO v_cupo FROM clases WHERE id_clase = p_id_clase;
    SELECT COUNT(*) INTO v_inscritos FROM inscripciones WHERE id_clase = p_id_clase;
    RETURN v_cupo - v_inscritos;
END$$

DROP FUNCTION IF EXISTS `fn_descifrar`$$
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_descifrar` (`p_dato` VARBINARY(255), `p_clave` VARCHAR(60)) RETURNS VARCHAR(100) CHARSET utf8mb4 COLLATE utf8mb4_general_ci DETERMINISTIC BEGIN
    RETURN CAST(AES_DECRYPT(p_dato, SHA2(p_clave, 512)) AS CHAR(100) CHARACTER SET utf8mb4);
END$$

DROP FUNCTION IF EXISTS `fn_dias_restantes`$$
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_dias_restantes` (`p_id_membresia` INT) RETURNS INT(11) READS SQL DATA BEGIN
    DECLARE v_fin DATE;
    SELECT fecha_fin INTO v_fin FROM membresias WHERE id_membresia = p_id_membresia;
    RETURN DATEDIFF(v_fin, CURDATE());
END$$

DROP FUNCTION IF EXISTS `fn_hash_pago`$$
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_hash_pago` (`p_id_pago` INT) RETURNS CHAR(64) CHARSET utf8mb4 COLLATE utf8mb4_general_ci READS SQL DATA BEGIN
    DECLARE v_hash CHAR(64);
    SELECT SHA2(CONCAT_WS('|', id_pago, id_socio, monto, fecha_pago, metodo), 256)
    INTO v_hash FROM pagos WHERE id_pago = p_id_pago;
    RETURN v_hash;
END$$

DROP FUNCTION IF EXISTS `fn_login`$$
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_login` (`p_usuario` VARCHAR(30), `p_clave` VARCHAR(60)) RETURNS TINYINT(4) READS SQL DATA BEGIN
    RETURN EXISTS (SELECT 1 FROM usuarios
                   WHERE usuario = p_usuario
                     AND clave_hash = SHA2(CONCAT(salt, p_clave), 256));
END$$

DROP FUNCTION IF EXISTS `fn_rol_login`$$
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_rol_login` (`p_usuario` VARCHAR(30), `p_clave` VARCHAR(100)) RETURNS VARCHAR(20) CHARSET utf8mb4 COLLATE utf8mb4_general_ci READS SQL DATA BEGIN
  -- Devuelve el rol si usuario y contrasena son correctos; si no, NULL
  IF fn_login(p_usuario, p_clave) = 1 THEN
    RETURN (SELECT rol FROM usuarios WHERE usuario = p_usuario LIMIT 1);
  END IF;
  RETURN NULL;
END$$

DROP FUNCTION IF EXISTS `fn_tiene_membresia_activa`$$
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_tiene_membresia_activa` (`p_id_socio` INT) RETURNS TINYINT(4) READS SQL DATA BEGIN
    RETURN EXISTS (SELECT 1 FROM membresias
                   WHERE id_socio = p_id_socio
                     AND estado = 'Activa'
                     AND fecha_fin >= CURDATE());
END$$

DROP FUNCTION IF EXISTS `fn_total_pagado_socio`$$
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_total_pagado_socio` (`p_id_socio` INT) RETURNS DECIMAL(10,2) READS SQL DATA BEGIN
    DECLARE v_total DECIMAL(10,2);
    SELECT COALESCE(SUM(monto), 0) INTO v_total FROM pagos WHERE id_socio = p_id_socio;
    RETURN v_total;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `asistencia`
--

DROP TABLE IF EXISTS `asistencia`;
CREATE TABLE `asistencia` (
  `id_asistencia` int(11) NOT NULL,
  `id_socio` int(11) NOT NULL,
  `fecha_hora` datetime DEFAULT current_timestamp()
) ;

--
-- Volcado de datos para la tabla `asistencia`
--

INSERT INTO `asistencia` (`id_asistencia`, `id_socio`, `fecha_hora`) VALUES
(1, 2, '2026-11-16 07:10:00'),
(2, 3, '2026-11-16 07:40:00'),
(3, 13, '2026-11-16 20:40:00'),
(4, 13, '2026-11-17 06:40:00'),
(5, 3, '2026-11-17 07:10:00'),
(6, 11, '2026-11-17 07:55:00'),
(7, 13, '2026-11-18 07:55:00'),
(8, 2, '2026-11-18 08:10:00'),
(9, 4, '2026-11-18 18:25:00'),
(10, 2, '2026-11-19 06:55:00'),
(11, 11, '2026-11-19 18:25:00'),
(12, 1, '2026-11-19 19:00:00'),
(13, 12, '2026-11-19 19:25:00'),
(14, 4, '2026-11-19 20:25:00'),
(15, 8, '2026-11-20 06:40:00'),
(16, 4, '2026-11-20 08:10:00'),
(17, 12, '2026-11-20 17:25:00'),
(18, 3, '2026-11-20 20:40:00'),
(19, 1, '2026-11-20 20:40:00'),
(20, 11, '2026-11-21 06:25:00'),
(21, 13, '2026-11-21 07:10:00'),
(22, 3, '2026-11-21 07:55:00'),
(23, 6, '2026-11-21 08:40:00'),
(24, 4, '2026-11-21 17:00:00'),
(25, 11, '2026-11-23 18:10:00'),
(26, 3, '2026-11-23 18:40:00'),
(27, 14, '2026-11-23 18:40:00'),
(28, 4, '2026-11-24 07:00:00'),
(29, 8, '2026-11-24 17:10:00'),
(30, 14, '2026-11-24 17:25:00'),
(31, 14, '2026-11-25 07:55:00'),
(32, 8, '2026-11-25 08:40:00'),
(33, 12, '2026-11-25 18:00:00'),
(34, 2, '2026-11-26 06:25:00'),
(35, 10, '2026-11-26 17:10:00'),
(36, 7, '2026-11-26 18:00:00'),
(37, 13, '2026-11-26 18:10:00'),
(38, 4, '2026-11-26 20:55:00'),
(39, 10, '2026-11-27 06:40:00'),
(40, 13, '2026-11-27 07:55:00'),
(41, 2, '2026-11-27 18:25:00'),
(42, 3, '2026-11-27 18:40:00'),
(43, 4, '2026-11-27 19:40:00'),
(44, 2, '2026-11-28 08:55:00'),
(45, 4, '2026-11-28 08:55:00'),
(46, 7, '2026-11-28 18:55:00'),
(47, 8, '2026-11-28 20:55:00');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `auditoria`
--

DROP TABLE IF EXISTS `auditoria`;
CREATE TABLE `auditoria` (
  `id_auditoria` int(11) NOT NULL,
  `tabla` varchar(30) DEFAULT NULL,
  `accion` varchar(20) DEFAULT NULL,
  `detalle` varchar(200) DEFAULT NULL,
  `fecha` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `auditoria`
--

INSERT INTO `auditoria` (`id_auditoria`, `tabla`, `accion`, `detalle`, `fecha`) VALUES
(1, 'membresias', 'UPDATE', 'Membresía 4 del socio 1: Activa -> Vencida', '2026-11-30 10:30:48');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `clases`
--

DROP TABLE IF EXISTS `clases`;
CREATE TABLE `clases` (
  `id_clase` int(11) NOT NULL,
  `nombre` varchar(60) NOT NULL,
  `instructor` varchar(60) DEFAULT NULL,
  `horario` datetime NOT NULL,
  `cupo` int(11) NOT NULL
) ;

--
-- Volcado de datos para la tabla `clases`
--

INSERT INTO `clases` (`id_clase`, `nombre`, `instructor`, `horario`, `cupo`) VALUES
(1, 'Funcional', 'Wilson Cevallos', '2026-11-30 07:00:00', 10),
(2, 'Funcional', 'Karla Jiménez', '2026-12-01 19:00:00', 12),
(3, 'Cardio', 'Wilson Cevallos', '2026-12-02 07:00:00', 10),
(4, 'Tonificación', 'Karla Jiménez', '2026-12-03 19:00:00', 12);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `inscripciones`
--

DROP TABLE IF EXISTS `inscripciones`;
CREATE TABLE `inscripciones` (
  `id_inscripcion` int(11) NOT NULL,
  `id_socio` int(11) NOT NULL,
  `id_clase` int(11) NOT NULL,
  `fecha_inscripcion` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `inscripciones`
--

INSERT INTO `inscripciones` (`id_inscripcion`, `id_socio`, `id_clase`, `fecha_inscripcion`) VALUES
(1, 6, 1, '2026-11-30 10:26:13'),
(2, 11, 1, '2026-11-30 10:26:13'),
(3, 14, 1, '2026-11-30 10:26:13'),
(4, 7, 2, '2026-11-30 10:26:13'),
(5, 13, 2, '2026-11-30 10:26:13'),
(6, 8, 2, '2026-11-30 10:26:13'),
(7, 4, 3, '2026-11-30 10:26:13'),
(8, 10, 3, '2026-11-30 10:26:13'),
(9, 6, 4, '2026-11-30 10:26:13'),
(10, 14, 4, '2026-11-30 10:26:13'),
(11, 11, 4, '2026-11-30 10:26:13');

--
-- Disparadores `inscripciones`
--
DROP TRIGGER IF EXISTS `trg_inscripcion_validar`;
DELIMITER $$
CREATE TRIGGER `trg_inscripcion_validar` BEFORE INSERT ON `inscripciones` FOR EACH ROW BEGIN
    DECLARE v_cupo INT;
    DECLARE v_inscritos INT;

    IF NOT EXISTS (SELECT 1 FROM membresias
                   WHERE id_socio = NEW.id_socio
                     AND estado = 'Activa'
                     AND fecha_fin >= CURDATE()) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El socio no tiene membresía activa';
    END IF;

    SELECT cupo INTO v_cupo FROM clases WHERE id_clase = NEW.id_clase;
    SELECT COUNT(*) INTO v_inscritos FROM inscripciones WHERE id_clase = NEW.id_clase;

    IF v_inscritos >= v_cupo THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La clase no tiene cupos disponibles';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `membresias`
--

DROP TABLE IF EXISTS `membresias`;
CREATE TABLE `membresias` (
  `id_membresia` int(11) NOT NULL,
  `id_socio` int(11) NOT NULL,
  `tipo` enum('Mensual','Trimestral','Anual') NOT NULL,
  `fecha_inicio` date NOT NULL,
  `fecha_fin` date NOT NULL,
  `estado` enum('Activa','Vencida') DEFAULT 'Activa'
) ;

--
-- Volcado de datos para la tabla `membresias`
--

INSERT INTO `membresias` (`id_membresia`, `id_socio`, `tipo`, `fecha_inicio`, `fecha_fin`, `estado`) VALUES
(1, 1, 'Mensual', '2026-10-03', '2026-11-02', 'Vencida'),
(2, 2, 'Mensual', '2026-10-05', '2026-11-04', 'Vencida'),
(3, 3, 'Mensual', '2026-10-11', '2026-11-10', 'Vencida'),
(4, 1, 'Mensual', '2026-11-02', '2026-12-02', 'Vencida'),
(5, 2, 'Mensual', '2026-11-04', '2026-12-04', 'Activa'),
(6, 3, 'Mensual', '2026-11-10', '2026-12-10', 'Activa'),
(7, 4, 'Trimestral', '2026-10-05', '2027-01-03', 'Activa'),
(8, 5, 'Mensual', '2026-10-01', '2026-10-31', 'Vencida'),
(9, 6, 'Anual', '2026-03-02', '2027-03-02', 'Activa'),
(10, 7, 'Mensual', '2026-11-20', '2026-12-20', 'Activa'),
(11, 8, 'Trimestral', '2026-09-15', '2026-12-14', 'Activa'),
(12, 9, 'Mensual', '2026-10-10', '2026-11-09', 'Vencida'),
(13, 10, 'Mensual', '2026-11-26', '2026-12-26', 'Activa'),
(14, 11, 'Anual', '2026-06-01', '2027-06-01', 'Activa'),
(15, 12, 'Mensual', '2026-11-03', '2026-12-03', 'Activa'),
(16, 13, 'Mensual', '2026-11-15', '2026-12-15', 'Activa'),
(17, 14, 'Trimestral', '2026-11-23', '2027-02-21', 'Activa');

--
-- Disparadores `membresias`
--
DROP TRIGGER IF EXISTS `trg_membresia_cambio_estado`;
DELIMITER $$
CREATE TRIGGER `trg_membresia_cambio_estado` AFTER UPDATE ON `membresias` FOR EACH ROW BEGIN
    IF OLD.estado <> NEW.estado THEN
        INSERT INTO auditoria (tabla, accion, detalle)
        VALUES ('membresias', 'UPDATE',
                CONCAT('Membresía ', OLD.id_membresia, ' del socio ', OLD.id_socio,
                       ': ', OLD.estado, ' -> ', NEW.estado));
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pagos`
--

DROP TABLE IF EXISTS `pagos`;
CREATE TABLE `pagos` (
  `id_pago` int(11) NOT NULL,
  `id_socio` int(11) NOT NULL,
  `monto` decimal(8,2) NOT NULL,
  `fecha_pago` date NOT NULL,
  `metodo` enum('Efectivo','Transferencia') NOT NULL
) ;

--
-- Volcado de datos para la tabla `pagos`
--

INSERT INTO `pagos` (`id_pago`, `id_socio`, `monto`, `fecha_pago`, `metodo`) VALUES
(1, 1, 30.00, '2026-10-03', 'Efectivo'),
(2, 2, 30.00, '2026-10-05', 'Efectivo'),
(3, 3, 30.00, '2026-10-11', 'Transferencia'),
(4, 1, 30.00, '2026-11-02', 'Efectivo'),
(5, 2, 30.00, '2026-11-04', 'Efectivo'),
(6, 3, 30.00, '2026-11-10', 'Transferencia'),
(7, 4, 80.00, '2026-10-05', 'Transferencia'),
(8, 5, 30.00, '2026-10-01', 'Efectivo'),
(9, 6, 300.00, '2026-03-02', 'Transferencia'),
(10, 7, 30.00, '2026-11-20', 'Efectivo'),
(11, 8, 80.00, '2026-09-15', 'Efectivo'),
(12, 9, 30.00, '2026-10-10', 'Efectivo'),
(13, 10, 30.00, '2026-11-26', 'Transferencia'),
(14, 11, 300.00, '2026-06-01', 'Transferencia'),
(15, 12, 30.00, '2026-11-03', 'Efectivo'),
(16, 13, 30.00, '2026-11-15', 'Efectivo'),
(17, 14, 80.00, '2026-11-23', 'Transferencia');

--
-- Disparadores `pagos`
--
DROP TRIGGER IF EXISTS `trg_pago_validar_monto`;
DELIMITER $$
CREATE TRIGGER `trg_pago_validar_monto` BEFORE INSERT ON `pagos` FOR EACH ROW BEGIN
    IF NEW.monto <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El monto del pago debe ser mayor a 0';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pagos_hash`
--

DROP TABLE IF EXISTS `pagos_hash`;
CREATE TABLE `pagos_hash` (
  `id_pago` int(11) NOT NULL,
  `hash_pago` char(64) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `pagos_hash`
--

INSERT INTO `pagos_hash` (`id_pago`, `hash_pago`) VALUES
(1, '334cd96e97f5e925a7fdd160f55405fb6410592a28bd93567c9a9c16aebc3343'),
(2, 'afdf6f23cc1a3af3809e6748a8ad2fc15df01f6b381bd3d2c9abd45895b74963'),
(3, 'cebc1309bdf9f529d66decabb8399626233dc8f7d103f85a573bf4442cfbff9b'),
(4, '824a20563d535f8a1fc41551d4c1323dcd90105a47fb73be4afb6f02b8013402'),
(5, '63cd9cc8e60ea3ef545f99968ef730e723d208f42d74b1fae5efb45911248727'),
(6, '42fe4a0f5707eebc31e44af25fb9f2462a5bf7d2029e39827da1f0b6fd510141'),
(7, 'ed3b32bb256693fe5da79fd3dfe2bfad40e3a32043a5a2052f903e370ec05a91'),
(8, '43994fa9086a19013fec252687b883f6ab7d68e86deaac0a8c5be675b0ebdff4'),
(9, '97fec23d4324586ab2095bd7c30ca7a9f4f00590e90314f09e9bb0d541b4bcba'),
(10, '546d552882be4fa3d773cf0eebe86f348c73a48a44d85bace77205eaca620997'),
(11, '7bd5005a1c05c0c0ef33ed17e9b95cf83452f5f283a00de1e1097e6b46ad3f15'),
(12, '87f22efaa28a35090c895738e929113940195d51b4c07c9a001beae31b50db8b'),
(13, 'ac8d555d08108d4390e6364016413b6f38e90eaf057cd028953e4499e8a871a4'),
(14, '0e3ffb1b70cf037a80eac658c73c488c5c1422b6ffdf226f03d3c8b448b500a1'),
(15, 'f9f80164071de3a734e9c3ffea7d3b690f9dd8d83e353a633877a01b43aaf51c'),
(16, '00dea6ee3839b03bf3b8bd0dc8c8b43dde32dd8ffec9cd82371542655f6159da'),
(17, 'cebe4232f39fd6d80a87ac2cd63fc1892a7258845ac5b85145ac95f6a5d5c02b');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `parametros`
--

DROP TABLE IF EXISTS `parametros`;
CREATE TABLE `parametros` (
  `clave` varchar(40) NOT NULL,
  `valor` decimal(10,2) NOT NULL,
  `descripcion` varchar(120) NOT NULL
) ;

--
-- Volcado de datos para la tabla `parametros`
--

INSERT INTO `parametros` (`clave`, `valor`, `descripcion`) VALUES
('aforo_maximo', 30.00, 'Personas que caben a la vez en el gimnasio'),
('dias_alerta_vencimiento', 7.00, 'Dias restantes para considerar una membresia por vencer'),
('duracion_estancia_min', 75.00, 'Minutos promedio que permanece un socio en el gimnasio'),
('umbral_asistencias_30d', 4.00, 'Menos asistencias que esto en 30 dias = posible abandono');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `planes`
--

DROP TABLE IF EXISTS `planes`;
CREATE TABLE `planes` (
  `tipo` enum('Mensual','Trimestral','Anual') NOT NULL,
  `precio` decimal(8,2) NOT NULL,
  `dias` int(11) NOT NULL
) ;

--
-- Volcado de datos para la tabla `planes`
--

INSERT INTO `planes` (`tipo`, `precio`, `dias`) VALUES
('Mensual', 30.00, 30),
('Trimestral', 80.00, 90),
('Anual', 300.00, 365);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `socios`
--

DROP TABLE IF EXISTS `socios`;
CREATE TABLE `socios` (
  `id_socio` int(11) NOT NULL,
  `cedula` varchar(10) NOT NULL,
  `nombre` varchar(60) NOT NULL,
  `apellido` varchar(60) NOT NULL,
  `telefono` varchar(15) DEFAULT NULL,
  `correo` varchar(80) DEFAULT NULL,
  `fecha_registro` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `socios`
--

INSERT INTO `socios` (`id_socio`, `cedula`, `nombre`, `apellido`, `telefono`, `correo`, `fecha_registro`) VALUES
(1, '2300451237', 'Carlos', 'Andrade', '0987412036', 'carlos.andrade@mail.com', '2026-01-12'),
(2, '2300872514', 'María', 'Cedeño', '0991203847', 'maria.cedeno@mail.com', '2026-01-20'),
(3, '2301124068', 'Luis', 'Zambrano', '0984567120', 'luis.zambrano@mail.com', '2026-02-03'),
(4, '2300667491', 'Daniela', 'Villacís', '0998120475', 'daniela.villacis@mail.com', '2026-02-17'),
(5, '2301350982', 'Jorge', 'Intriago', '0983307721', 'jorge.intriago@mail.com', '2026-03-01'),
(6, '2300219845', 'Paola', 'Mendoza', '0996641208', 'paola.mendoza@mail.com', '2026-03-02'),
(7, '2301078326', 'Kevin', 'Loor', '0989034512', 'kevin.loor@mail.com', '2026-04-14'),
(8, '2300594713', 'Andrea', 'Bravo', '0992786031', 'andrea.bravo@mail.com', '2026-05-05'),
(9, '2301236850', 'Diego', 'Aguavil', '0985519064', 'diego.aguavil@mail.com', '2026-06-09'),
(10, '2300738169', 'Gabriela', 'Tello', '0997302186', 'gabriela.tello@mail.com', '2026-07-21'),
(11, '2301409257', 'Marco', 'Vera', '0981476293', 'marco.vera@mail.com', '2026-06-01'),
(12, '2300985326', 'Stefany', 'Quishpe', '0994208517', 'stefany.quishpe@mail.com', '2026-08-11'),
(13, '2301162740', 'Fernando', 'Alcívar', '0986653802', 'fernando.alcivar@mail.com', '2026-09-08'),
(14, '2300341978', 'Lorena', 'Moreira', '0993918470', 'lorena.moreira@mail.com', '2026-10-19');

--
-- Disparadores `socios`
--
DROP TRIGGER IF EXISTS `trg_socio_eliminado`;
DELIMITER $$
CREATE TRIGGER `trg_socio_eliminado` AFTER DELETE ON `socios` FOR EACH ROW BEGIN
    INSERT INTO auditoria (tabla, accion, detalle)
    VALUES ('socios', 'DELETE',
            CONCAT('Socio eliminado: ', OLD.cedula, ' - ', OLD.nombre, ' ', OLD.apellido));
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `socios_cifrados`
--

DROP TABLE IF EXISTS `socios_cifrados`;
CREATE TABLE `socios_cifrados` (
  `id_socio` int(11) NOT NULL,
  `cedula_cifrada` varbinary(255) NOT NULL,
  `telefono_cifrado` varbinary(255) DEFAULT NULL,
  `correo_cifrado` varbinary(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `socios_cifrados`
--

INSERT INTO `socios_cifrados` (`id_socio`, `cedula_cifrada`, `telefono_cifrado`, `correo_cifrado`) VALUES
(1, 0x2b8705d191550178ad0f879bff8a067c, 0xee7a0723dcfbeb1f613a038bb3072006, 0x945bad27e0e116ffd547811871c8926a03f27c801f664fec0527d1c02588dc7d),
(2, 0x9e94614bf09ba8d07b486db59e1e7ba5, 0xf519fdd70cf39e99d3a6bc754a963423, 0x7be63431ecc2914d5540b2e82f0d98a301756a08207ce4ade56125cd2398b9e0),
(3, 0x707502cbec83b4ddfcfff35cbf1ca7a8, 0xa4b1f27cf3a6ac284b16752aa18d46e0, 0xed65ceabfd505ade2303b04ac1ab571d2c0d1b6c3d2f926147a47955380d0907),
(4, 0xbceaef637df51c23c53c017d871b86dd, 0x67e6be338fec87e3c0f935b5717117bc, 0xe557b24e5e903644730a15a7a6550e6d20a336adf9a3e26c5997a406d984edf2),
(5, 0x02051fea34a78a4772c53899691265d2, 0x3d07660c9333994dc7f4c546866ce4e1, 0x9d38a9bd168b4dc21721b5fd8afdacba03f27c801f664fec0527d1c02588dc7d),
(6, 0x13e4f87fc4977b9218c02a3d43eb62cb, 0xedb6a33a6b616c15377411bb89eab9e4, 0x22e5ba24f9e9822e5d38b9d85ff699592c0d1b6c3d2f926147a47955380d0907),
(7, 0xe0c552a673a3a3fccdefe9018ab9ebec, 0xd9db712f99a7248fd688013036799108, 0x91d9e40ae4421541c67ac95d4a5652fb7926bc2849f3540d6b3e3ba6a4c520b4),
(8, 0x89a25013ef7654e9958921376375d3fa, 0x539d47c6d09da2433c64e54a0108369f, 0xddeb245334576c430ea930299e48c41001756a08207ce4ade56125cd2398b9e0),
(9, 0xd2af4aa113df724b5944b82f61bc4575, 0x96eaa9fd0f513fb9a702b3da1c317b65, 0xd8efc3824ad4859d1befcedd33b62a782c0d1b6c3d2f926147a47955380d0907),
(10, 0xdcd139e48ad7e2d4e69bbffc3c50631d, 0x5f36f6cc4e759b9b366bbf4ac1f1e59e, 0xd959481ce8c788cc4412f4d91e8ddc0503f27c801f664fec0527d1c02588dc7d),
(11, 0xe3bc58a88692064e6d60d0f574311b17, 0xefa54289e046ebcc8d243a39350f3409, 0x4d68f733c9ee9f9e30a79f7e4a6667d47926bc2849f3540d6b3e3ba6a4c520b4),
(12, 0xe058b382a912cee0f25d8d4bffaeae9c, 0xb821c363e6be53003a2811aba7fbde70, 0x92b33a0ab03a7dd13cd706acbb9970817f93d99cddaa2d8de404b5dffdb9b8dd),
(13, 0x956257945b2aa72b4a1bb20b8c24e1e1, 0x84bc2b7bc251da6199b0571328fe2b8d, 0x124a52cb88f44c556491884505d589d920a336adf9a3e26c5997a406d984edf2),
(14, 0xfc1df6f12d453dd88cdd3a0bebe0306f, 0x8430aa00d323db0b143ad612da8a6ac9, 0x7c85f8a3f52632b17ccd37852c9b2cb003f27c801f664fec0527d1c02588dc7d);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

DROP TABLE IF EXISTS `usuarios`;
CREATE TABLE `usuarios` (
  `id_usuario` int(11) NOT NULL,
  `usuario` varchar(30) NOT NULL,
  `salt` char(32) NOT NULL,
  `clave_hash` char(64) NOT NULL,
  `rol` enum('Administrador','Encargado','Consulta') NOT NULL,
  `creado` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`id_usuario`, `usuario`, `salt`, `clave_hash`, `rol`, `creado`) VALUES
(6, 'encargado_manana', 'a81245c9ed3611f19dc9dc4546d07f4f', 'aa512aa7a9dfeb6bc277c38e9eaf2ba8226c5f5918097cfd5a91f265846ad749', 'Encargado', '2026-11-30 22:24:02'),
(7, 'encargado_noche', 'a812d335ed3611f19dc9dc4546d07f4f', 'a0ba310e1b4eb112dc582b5ec9a23edb4257c2b924a967533328cbcced15c419', 'Encargado', '2026-11-30 22:24:02'),
(8, 'admin', '03476594f4d211f1890ddc4546d07f4f', '357becbe65acd4e98609b4df09fedb168cff785d81c2cffbc092bb51e991573a', 'Administrador', '2026-12-10 14:43:46'),
(9, 'encargado', '03480c70f4d211f1890ddc4546d07f4f', 'a5c60e42e9e4c23deb333ccdf385051a557ab76b864ca201e19a575e0dcef204', 'Encargado', '2026-12-10 14:43:46'),
(10, 'consulta', '0348a72af4d211f1890ddc4546d07f4f', 'dc563be1d4bfaf7d3fb86b609ea89b2eea461b37a4445bd480184ac6eb4999ae', 'Consulta', '2026-12-10 14:43:46');

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vw_asistencia_hoy`
-- (Véase abajo para la vista actual)
--
DROP VIEW IF EXISTS `vw_asistencia_hoy`;
CREATE TABLE `vw_asistencia_hoy` (
`socio` varchar(121)
,`fecha_hora` datetime
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vw_ingresos_mensuales`
-- (Véase abajo para la vista actual)
--
DROP VIEW IF EXISTS `vw_ingresos_mensuales`;
CREATE TABLE `vw_ingresos_mensuales` (
`mes` varchar(7)
,`metodo` enum('Efectivo','Transferencia')
,`num_pagos` bigint(21)
,`total` decimal(30,2)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vw_inscripciones_clase`
-- (Véase abajo para la vista actual)
--
DROP VIEW IF EXISTS `vw_inscripciones_clase`;
CREATE TABLE `vw_inscripciones_clase` (
`clase` varchar(60)
,`horario` datetime
,`instructor` varchar(60)
,`socio` varchar(121)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vw_membresias_por_vencer`
-- (Véase abajo para la vista actual)
--
DROP VIEW IF EXISTS `vw_membresias_por_vencer`;
CREATE TABLE `vw_membresias_por_vencer` (
`cedula` varchar(10)
,`socio` varchar(121)
,`telefono` varchar(15)
,`tipo` enum('Mensual','Trimestral','Anual')
,`fecha_fin` date
,`dias_restantes` int(7)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vw_membresias_socios`
-- (Véase abajo para la vista actual)
--
DROP VIEW IF EXISTS `vw_membresias_socios`;
CREATE TABLE `vw_membresias_socios` (
`cedula` varchar(10)
,`socio` varchar(121)
,`tipo` enum('Mensual','Trimestral','Anual')
,`fecha_inicio` date
,`fecha_fin` date
,`estado` enum('Activa','Vencida')
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vw_ocupacion_clases`
-- (Véase abajo para la vista actual)
--
DROP VIEW IF EXISTS `vw_ocupacion_clases`;
CREATE TABLE `vw_ocupacion_clases` (
`id_clase` int(11)
,`clase` varchar(60)
,`instructor` varchar(60)
,`horario` datetime
,`cupo` int(11)
,`inscritos` bigint(21)
,`disponibles` bigint(22)
,`porcentaje` decimal(25,1)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vw_ocupacion_franja`
-- (Véase abajo para la vista actual)
--
DROP VIEW IF EXISTS `vw_ocupacion_franja`;
CREATE TABLE `vw_ocupacion_franja` (
`dia_num` int(3)
,`dia` varchar(9)
,`hora` int(2)
,`asistencias` bigint(21)
,`dias_registrados` bigint(21)
,`promedio_por_dia` decimal(22,1)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vw_pagos_alterados`
-- (Véase abajo para la vista actual)
--
DROP VIEW IF EXISTS `vw_pagos_alterados`;
CREATE TABLE `vw_pagos_alterados` (
`id_pago` int(11)
,`monto` decimal(8,2)
,`hash_guardado` char(64)
,`hash_actual` char(64)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vw_reporte_pagos`
-- (Véase abajo para la vista actual)
--
DROP VIEW IF EXISTS `vw_reporte_pagos`;
CREATE TABLE `vw_reporte_pagos` (
`id_pago` int(11)
,`socio` varchar(121)
,`monto` decimal(8,2)
,`fecha_pago` date
,`metodo` enum('Efectivo','Transferencia')
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vw_riesgo_abandono`
-- (Véase abajo para la vista actual)
--
DROP VIEW IF EXISTS `vw_riesgo_abandono`;
CREATE TABLE `vw_riesgo_abandono` (
`cedula` varchar(10)
,`socio` varchar(121)
,`telefono` varchar(15)
,`asistencias_30d` bigint(21)
,`dias_restantes` int(7)
,`nivel_riesgo` varchar(5)
);

-- --------------------------------------------------------

--
-- Estructura para la vista `vw_asistencia_hoy`
--
DROP TABLE IF EXISTS `vw_asistencia_hoy`;

DROP VIEW IF EXISTS `vw_asistencia_hoy`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_asistencia_hoy`  AS SELECT concat(`s`.`nombre`,' ',`s`.`apellido`) AS `socio`, `a`.`fecha_hora` AS `fecha_hora` FROM (`asistencia` `a` join `socios` `s` on(`s`.`id_socio` = `a`.`id_socio`)) WHERE cast(`a`.`fecha_hora` as date) = curdate() ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vw_ingresos_mensuales`
--
DROP TABLE IF EXISTS `vw_ingresos_mensuales`;

DROP VIEW IF EXISTS `vw_ingresos_mensuales`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_ingresos_mensuales`  AS SELECT date_format(`pagos`.`fecha_pago`,'%Y-%m') AS `mes`, `pagos`.`metodo` AS `metodo`, count(0) AS `num_pagos`, sum(`pagos`.`monto`) AS `total` FROM `pagos` GROUP BY date_format(`pagos`.`fecha_pago`,'%Y-%m'), `pagos`.`metodo` ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vw_inscripciones_clase`
--
DROP TABLE IF EXISTS `vw_inscripciones_clase`;

DROP VIEW IF EXISTS `vw_inscripciones_clase`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_inscripciones_clase`  AS SELECT `c`.`nombre` AS `clase`, `c`.`horario` AS `horario`, `c`.`instructor` AS `instructor`, concat(`s`.`nombre`,' ',`s`.`apellido`) AS `socio` FROM ((`inscripciones` `i` join `clases` `c` on(`c`.`id_clase` = `i`.`id_clase`)) join `socios` `s` on(`s`.`id_socio` = `i`.`id_socio`)) ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vw_membresias_por_vencer`
--
DROP TABLE IF EXISTS `vw_membresias_por_vencer`;

DROP VIEW IF EXISTS `vw_membresias_por_vencer`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_membresias_por_vencer`  AS SELECT `s`.`cedula` AS `cedula`, concat(`s`.`nombre`,' ',`s`.`apellido`) AS `socio`, `s`.`telefono` AS `telefono`, `m`.`tipo` AS `tipo`, `m`.`fecha_fin` AS `fecha_fin`, to_days(`m`.`fecha_fin`) - to_days(curdate()) AS `dias_restantes` FROM (`membresias` `m` join `socios` `s` on(`s`.`id_socio` = `m`.`id_socio`)) WHERE `m`.`estado` = 'Activa' AND `m`.`fecha_fin` between curdate() and curdate() + interval 7 day ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vw_membresias_socios`
--
DROP TABLE IF EXISTS `vw_membresias_socios`;

DROP VIEW IF EXISTS `vw_membresias_socios`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_membresias_socios`  AS SELECT `s`.`cedula` AS `cedula`, concat(`s`.`nombre`,' ',`s`.`apellido`) AS `socio`, `m`.`tipo` AS `tipo`, `m`.`fecha_inicio` AS `fecha_inicio`, `m`.`fecha_fin` AS `fecha_fin`, `m`.`estado` AS `estado` FROM (`membresias` `m` join `socios` `s` on(`s`.`id_socio` = `m`.`id_socio`)) ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vw_ocupacion_clases`
--
DROP TABLE IF EXISTS `vw_ocupacion_clases`;

DROP VIEW IF EXISTS `vw_ocupacion_clases`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_ocupacion_clases`  AS SELECT `c`.`id_clase` AS `id_clase`, `c`.`nombre` AS `clase`, `c`.`instructor` AS `instructor`, `c`.`horario` AS `horario`, `c`.`cupo` AS `cupo`, count(`i`.`id_inscripcion`) AS `inscritos`, `c`.`cupo`- count(`i`.`id_inscripcion`) AS `disponibles`, round(count(`i`.`id_inscripcion`) * 100 / `c`.`cupo`,1) AS `porcentaje` FROM (`clases` `c` left join `inscripciones` `i` on(`i`.`id_clase` = `c`.`id_clase`)) GROUP BY `c`.`id_clase`, `c`.`nombre`, `c`.`instructor`, `c`.`horario`, `c`.`cupo` ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vw_ocupacion_franja`
--
DROP TABLE IF EXISTS `vw_ocupacion_franja`;

DROP VIEW IF EXISTS `vw_ocupacion_franja`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_ocupacion_franja`  AS SELECT weekday(`a`.`fecha_hora`) + 1 AS `dia_num`, elt(weekday(`a`.`fecha_hora`) + 1,'Lunes','Martes','Miércoles','Jueves','Viernes','Sábado','Domingo') AS `dia`, hour(`a`.`fecha_hora`) AS `hora`, count(0) AS `asistencias`, `d`.`dias_registrados` AS `dias_registrados`, round(count(0) / `d`.`dias_registrados`,1) AS `promedio_por_dia` FROM (`asistencia` `a` join (select weekday(`asistencia`.`fecha_hora`) AS `dia_sem`,count(distinct cast(`asistencia`.`fecha_hora` as date)) AS `dias_registrados` from `asistencia` group by weekday(`asistencia`.`fecha_hora`)) `d` on(`d`.`dia_sem` = weekday(`a`.`fecha_hora`))) GROUP BY weekday(`a`.`fecha_hora`), hour(`a`.`fecha_hora`), `d`.`dias_registrados` ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vw_pagos_alterados`
--
DROP TABLE IF EXISTS `vw_pagos_alterados`;

DROP VIEW IF EXISTS `vw_pagos_alterados`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_pagos_alterados`  AS SELECT `p`.`id_pago` AS `id_pago`, `p`.`monto` AS `monto`, `h`.`hash_pago` AS `hash_guardado`, `fn_hash_pago`(`p`.`id_pago`) AS `hash_actual` FROM (`pagos` `p` join `pagos_hash` `h` on(`h`.`id_pago` = `p`.`id_pago`)) WHERE `h`.`hash_pago` <> `fn_hash_pago`(`p`.`id_pago`) ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vw_reporte_pagos`
--
DROP TABLE IF EXISTS `vw_reporte_pagos`;

DROP VIEW IF EXISTS `vw_reporte_pagos`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_reporte_pagos`  AS SELECT `p`.`id_pago` AS `id_pago`, concat(`s`.`nombre`,' ',`s`.`apellido`) AS `socio`, `p`.`monto` AS `monto`, `p`.`fecha_pago` AS `fecha_pago`, `p`.`metodo` AS `metodo` FROM (`pagos` `p` join `socios` `s` on(`s`.`id_socio` = `p`.`id_socio`)) ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vw_riesgo_abandono`
--
DROP TABLE IF EXISTS `vw_riesgo_abandono`;

DROP VIEW IF EXISTS `vw_riesgo_abandono`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_riesgo_abandono`  AS SELECT `s`.`cedula` AS `cedula`, concat(`s`.`nombre`,' ',`s`.`apellido`) AS `socio`, `s`.`telefono` AS `telefono`, (select count(0) from `asistencia` `a` where `a`.`id_socio` = `s`.`id_socio` and `a`.`fecha_hora` >= curdate() - interval 30 day) AS `asistencias_30d`, to_days(`m`.`fecha_fin`) - to_days(curdate()) AS `dias_restantes`, CASE WHEN (select count(0) from `asistencia` `a` where `a`.`id_socio` = `s`.`id_socio` AND `a`.`fecha_hora` >= curdate() - interval 30 day) < 4 AND to_days(`m`.`fecha_fin`) - to_days(curdate()) <= 7 THEN 'Alto' WHEN (select count(0) from `asistencia` `a` where `a`.`id_socio` = `s`.`id_socio` AND `a`.`fecha_hora` >= curdate() - interval 30 day) < 4 OR to_days(`m`.`fecha_fin`) - to_days(curdate()) <= 7 THEN 'Medio' ELSE 'Bajo' END AS `nivel_riesgo` FROM (`socios` `s` join (select `membresias`.`id_socio` AS `id_socio`,max(`membresias`.`fecha_fin`) AS `fecha_fin` from `membresias` where `membresias`.`estado` = 'Activa' and `membresias`.`fecha_fin` >= curdate() group by `membresias`.`id_socio`) `m` on(`m`.`id_socio` = `s`.`id_socio`)) ;

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `asistencia`
--
ALTER TABLE `asistencia`
  ADD PRIMARY KEY (`id_asistencia`),
  ADD KEY `asistencia_ibfk_1` (`id_socio`);

--
-- Indices de la tabla `auditoria`
--
ALTER TABLE `auditoria`
  ADD PRIMARY KEY (`id_auditoria`);

--
-- Indices de la tabla `clases`
--
ALTER TABLE `clases`
  ADD PRIMARY KEY (`id_clase`);

--
-- Indices de la tabla `inscripciones`
--
ALTER TABLE `inscripciones`
  ADD PRIMARY KEY (`id_inscripcion`),
  ADD KEY `inscripciones_ibfk_1` (`id_socio`),
  ADD KEY `inscripciones_ibfk_2` (`id_clase`);

--
-- Indices de la tabla `membresias`
--
ALTER TABLE `membresias`
  ADD PRIMARY KEY (`id_membresia`),
  ADD KEY `membresias_ibfk_1` (`id_socio`);

--
-- Indices de la tabla `pagos`
--
ALTER TABLE `pagos`
  ADD PRIMARY KEY (`id_pago`),
  ADD KEY `pagos_ibfk_1` (`id_socio`);

--
-- Indices de la tabla `pagos_hash`
--
ALTER TABLE `pagos_hash`
  ADD PRIMARY KEY (`id_pago`);

--
-- Indices de la tabla `parametros`
--
ALTER TABLE `parametros`
  ADD PRIMARY KEY (`clave`);

--
-- Indices de la tabla `planes`
--
ALTER TABLE `planes`
  ADD PRIMARY KEY (`tipo`);

--
-- Indices de la tabla `socios`
--
ALTER TABLE `socios`
  ADD PRIMARY KEY (`id_socio`),
  ADD UNIQUE KEY `uq_socios_cedula` (`cedula`);

--
-- Indices de la tabla `socios_cifrados`
--
ALTER TABLE `socios_cifrados`
  ADD PRIMARY KEY (`id_socio`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id_usuario`),
  ADD UNIQUE KEY `uq_usuario` (`usuario`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `asistencia`
--
ALTER TABLE `asistencia`
  MODIFY `id_asistencia` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `auditoria`
--
ALTER TABLE `auditoria`
  MODIFY `id_auditoria` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `clases`
--
ALTER TABLE `clases`
  MODIFY `id_clase` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `inscripciones`
--
ALTER TABLE `inscripciones`
  MODIFY `id_inscripcion` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT de la tabla `membresias`
--
ALTER TABLE `membresias`
  MODIFY `id_membresia` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `pagos`
--
ALTER TABLE `pagos`
  MODIFY `id_pago` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `socios`
--
ALTER TABLE `socios`
  MODIFY `id_socio` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id_usuario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `asistencia`
--
ALTER TABLE `asistencia`
  ADD CONSTRAINT `asistencia_ibfk_1` FOREIGN KEY (`id_socio`) REFERENCES `socios` (`id_socio`);

--
-- Filtros para la tabla `inscripciones`
--
ALTER TABLE `inscripciones`
  ADD CONSTRAINT `inscripciones_ibfk_1` FOREIGN KEY (`id_socio`) REFERENCES `socios` (`id_socio`),
  ADD CONSTRAINT `inscripciones_ibfk_2` FOREIGN KEY (`id_clase`) REFERENCES `clases` (`id_clase`);

--
-- Filtros para la tabla `membresias`
--
ALTER TABLE `membresias`
  ADD CONSTRAINT `membresias_ibfk_1` FOREIGN KEY (`id_socio`) REFERENCES `socios` (`id_socio`);

--
-- Filtros para la tabla `pagos`
--
ALTER TABLE `pagos`
  ADD CONSTRAINT `pagos_ibfk_1` FOREIGN KEY (`id_socio`) REFERENCES `socios` (`id_socio`);

--
-- Filtros para la tabla `pagos_hash`
--
ALTER TABLE `pagos_hash`
  ADD CONSTRAINT `fk_hash_pago` FOREIGN KEY (`id_pago`) REFERENCES `pagos` (`id_pago`);

--
-- Filtros para la tabla `socios_cifrados`
--
ALTER TABLE `socios_cifrados`
  ADD CONSTRAINT `fk_cifrados_socio` FOREIGN KEY (`id_socio`) REFERENCES `socios` (`id_socio`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
