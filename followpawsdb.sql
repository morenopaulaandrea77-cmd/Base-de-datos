-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 05-12-2026 a las 02:32:04
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `followpawsdb`
--

DELIMITER $$
--
-- Procedimientos
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_contar_citas_veterinario` (IN `p_id_veterinario` INT, OUT `p_total_citas` INT)   BEGIN
    SELECT COUNT(*)
    INTO p_total_citas
    FROM Cita
    WHERE id_veterinario = p_id_veterinario;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registrar_cita` (IN `p_id_motivo_cita` INT, IN `p_id_cliente` INT, IN `p_id_mascota` INT, IN `p_id_veterinario` INT, IN `p_fecha_hora` DATETIME, IN `p_observaciones` VARCHAR(255))   BEGIN
    INSERT INTO Cita (
        id_motivo_cita, id_cliente, id_mascota, id_veterinario,
        fecha_hora, observaciones, estado_cita
    )
    VALUES (
        p_id_motivo_cita, p_id_cliente, p_id_mascota, p_id_veterinario,
        p_fecha_hora, p_observaciones, 'Pendiente'
    );
END$$

--
-- Funciones
--
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_edad_mascota` (`p_id_mascota` INT) RETURNS INT(11) DETERMINISTIC BEGIN
    DECLARE v_edad INT;
    SELECT TIMESTAMPDIFF(YEAR, fecha_de_nacimiento, CURDATE())
    INTO v_edad
    FROM mascota
    WHERE id_mascota = p_id_mascota;
    RETURN v_edad;
END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `fn_total_vacunas_mascota` (`p_id_mascota` INT) RETURNS INT(11) DETERMINISTIC BEGIN
    DECLARE v_total INT;
    SELECT COUNT(*)
    INTO v_total
    FROM Aplicacion_Vacuna
    WHERE id_mascota = p_id_mascota;
    RETURN v_total;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `alergias`
--

CREATE TABLE `alergias` (
  `id_alergia` int(11) NOT NULL,
  `id_mascota` int(11) NOT NULL,
  `tipo_alergia` varchar(45) NOT NULL,
  `nombre` varchar(45) NOT NULL,
  `descripcion` varchar(255) NOT NULL,
  `severidad` varchar(45) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `alergias`
--

INSERT INTO `alergias` (`id_alergia`, `id_mascota`, `tipo_alergia`, `nombre`, `descripcion`, `severidad`) VALUES
(1, 1, 'Alimentaria', 'Alergia al pollo', 'Presenta picazon y dermatitis al consumir pollo', 'Moderada'),
(2, 2, 'Ambiental', 'Alergia al polen', 'Estornudos frecuentes en temporada de floracion', 'Leve'),
(3, 3, 'Medicamentosa', 'Alergia a la penicilina', 'Reaccion cutanea tras aplicacion', 'Alta'),
(4, 4, 'Alimentaria', 'Alergia a lacteos', 'Molestias digestivas al consumir lacteos', 'Leve'),
(5, 5, 'Ambiental', 'Alergia a acaros', 'Picazon constante en epoca de humedad', 'Moderada');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `aplicacion_vacuna`
--

CREATE TABLE `aplicacion_vacuna` (
  `id_aplicacion_vacuna` int(11) NOT NULL,
  `id_mascota` int(11) NOT NULL,
  `id_vacuna` int(11) NOT NULL,
  `id_veterinario` int(11) NOT NULL,
  `fecha_aplicacion` date NOT NULL,
  `dosis` varchar(45) NOT NULL,
  `lote` varchar(45) NOT NULL,
  `fecha_proxima_dosis` date NOT NULL,
  `observaciones` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `aplicacion_vacuna`
--

INSERT INTO `aplicacion_vacuna` (`id_aplicacion_vacuna`, `id_mascota`, `id_vacuna`, `id_veterinario`, `fecha_aplicacion`, `dosis`, `lote`, `fecha_proxima_dosis`, `observaciones`) VALUES
(1, 1, 1, 1, '2026-09-06', '1 dosis', 'RAB2026A01', '2027-06-15', 'Sin reacciones adversas'),
(2, 2, 4, 2, '2026-09-06', '1 dosis', 'TRF2026D04', '2027-09-25', 'Sin reacciones adversas'),
(3, 3, 2, 3, '2026-09-06', '1 dosis', 'PAR2026B02', '2027-08-20', 'Sin reacciones adversas'),
(4, 4, 5, 4, '2026-09-06', '1 dosis', 'LEF2026E05', '2027-11-30', 'Sin reacciones adversas'),
(5, 5, 3, 5, '2026-09-06', '1 dosis', 'MOC2026C03', '2027-05-10', 'Sin reacciones adversas');

--
-- Disparadores `aplicacion_vacuna`
--
DELIMITER $$
CREATE TRIGGER `trg_actualizar_estado_tras_vacuna` AFTER INSERT ON `aplicacion_vacuna` FOR EACH ROW BEGIN
    UPDATE mascota
    SET estado_salud = CONCAT('Saludable - Vacunada el ', NEW.fecha_aplicacion)
    WHERE id_mascota = NEW.id_mascota;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cita`
--

CREATE TABLE `cita` (
  `id_cita` int(11) NOT NULL,
  `id_motivo_cita` int(11) NOT NULL,
  `id_cliente` int(11) NOT NULL,
  `id_mascota` int(11) NOT NULL,
  `id_veterinario` int(11) NOT NULL,
  `fecha_hora` datetime NOT NULL,
  `observaciones` varchar(255) NOT NULL,
  `estado_cita` varchar(45) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `cita`
--

INSERT INTO `cita` (`id_cita`, `id_motivo_cita`, `id_cliente`, `id_mascota`, `id_veterinario`, `fecha_hora`, `observaciones`, `estado_cita`) VALUES
(1, 1, 1, 1, 1, '2026-09-15 09:00:00', 'Chequeo de rutina', 'Completada'),
(2, 2, 2, 2, 2, '2026-09-16 10:30:00', 'Aplicacion de vacuna anual', 'Completada'),
(3, 3, 3, 3, 3, '2026-09-18 14:00:00', 'Cirugia menor programada', 'Pendiente'),
(4, 4, 4, 4, 4, '2026-09-20 11:15:00', 'Seguimiento post cirugia', 'Pendiente'),
(5, 5, 5, 5, 5, '2026-09-10 16:45:00', 'Ingreso por emergencia', 'Completada');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `citas`
--

CREATE TABLE `citas` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `mascota_nombre` varchar(255) NOT NULL,
  `fecha` date NOT NULL,
  `hora` varchar(10) NOT NULL,
  `motivo` varchar(255) NOT NULL,
  `veterinario` varchar(255) NOT NULL,
  `estado` varchar(30) NOT NULL DEFAULT 'Pendiente',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `citas`
--

INSERT INTO `citas` (`id`, `mascota_nombre`, `fecha`, `hora`, `motivo`, `veterinario`, `estado`, `created_at`, `updated_at`) VALUES
(2, 'Luna', '2026-09-20', '09:30', 'Control de peso', 'Dra.Sofia Rivas', 'Completada', '2026-12-05 05:34:55', '2026-12-05 05:34:55'),
(3, 'Max', '2026-11-04', '10:30', 'Desparacitacion', 'Dra. Adres Mejia', 'Completada', '2026-12-05 05:36:30', '2026-12-05 05:36:30'),
(4, 'Coco', '2026-11-24', '11:30', 'Corte de uñas', 'Dr. Adres Mejia', 'Cancelada', '2026-12-05 05:37:33', '2026-12-05 05:37:33'),
(5, 'Max', '2026-12-09', '08:30', 'Control general', 'Dra. Sofia Rivas', 'Confirmada', '2026-12-05 05:38:48', '2026-12-05 05:38:48'),
(6, 'Luna', '2026-12-16', '13:30', 'Vacunacion anual', 'Dr. Adres Mejia', 'Pendiente', '2026-12-05 05:39:57', '2026-12-05 05:39:57'),
(7, 'Coco', '2026-12-14', '07:30', 'Revicion dental', 'Dra. Sofia Rivas', 'Confirmada', '2026-12-05 05:40:58', '2026-12-05 05:40:58');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cliente`
--

CREATE TABLE `cliente` (
  `id_cliente` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `telefono` varchar(20) NOT NULL,
  `direccion` varchar(100) NOT NULL,
  `estado` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `cliente`
--

INSERT INTO `cliente` (`id_cliente`, `id_usuario`, `nombre`, `telefono`, `direccion`, `estado`) VALUES
(1, 1, 'Ana Gomez', '3001112233', 'Calle 10 # 5-20', 'Activo'),
(2, 2, 'Carlos Perez', '3002223344', 'Carrera 15 # 8-30', 'Activo'),
(3, 3, 'Laura Diaz', '3003334455', 'Avenida 30 # 12-45', 'Activo'),
(4, 4, 'Mario Rojas', '3004445566', 'Calle 45 # 20-10', 'Activo'),
(5, 5, 'Sofia Lopez', '3005556677', 'Carrera 7 # 14-22', 'Activo');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cliente_mascota`
--

CREATE TABLE `cliente_mascota` (
  `id_cliente` int(11) NOT NULL,
  `id_mascota` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `cliente_mascota`
--

INSERT INTO `cliente_mascota` (`id_cliente`, `id_mascota`) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `estado`
--

CREATE TABLE `estado` (
  `id_estado` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `estado` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `estado`
--

INSERT INTO `estado` (`id_estado`, `id_usuario`, `estado`) VALUES
(1, 1, 'Activo'),
(2, 2, 'Activo'),
(3, 3, 'Inactivo'),
(4, 4, 'Activo'),
(5, 5, 'Activo');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `historia_clinica`
--

CREATE TABLE `historia_clinica` (
  `id_historia_clinica` int(11) NOT NULL,
  `id_cita` int(11) NOT NULL,
  `motivo_consulta` varchar(100) NOT NULL,
  `diagnostico` varchar(255) NOT NULL,
  `tratamiento` varchar(255) NOT NULL,
  `observaciones` varchar(255) NOT NULL,
  `costo_consulta` decimal(10,2) NOT NULL,
  `fecha` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `historia_clinica`
--

INSERT INTO `historia_clinica` (`id_historia_clinica`, `id_cita`, `motivo_consulta`, `diagnostico`, `tratamiento`, `observaciones`, `costo_consulta`, `fecha`) VALUES
(1, 1, 'Chequeo de rutina', 'Estado de salud normal', 'Ninguno', 'Mascota en optimas condiciones', 50000.00, '2026-09-15'),
(2, 2, 'Vacunacion anual', 'Apto para vacunacion', 'Aplicacion de vacuna Triple Felina', 'Sin reacciones adversas', 45000.00, '2026-09-16'),
(3, 3, 'Evaluacion pre-cirugia', 'Requiere cirugia menor', 'Programacion de cirugia', 'Se recomienda ayuno previo', 80000.00, '2026-09-18'),
(4, 4, 'Control post-operatorio', 'Recuperacion favorable', 'Cambio de vendaje', 'Continuar con reposo', 40000.00, '2026-09-20'),
(5, 5, 'Atencion de emergencia', 'Intoxicacion leve', 'Suero y observacion 24h', 'Mascota estabilizada', 120000.00, '2026-09-10');

--
-- Disparadores `historia_clinica`
--
DELIMITER $$
CREATE TRIGGER `trg_validar_costo_consulta` BEFORE INSERT ON `historia_clinica` FOR EACH ROW BEGIN
    IF NEW.costo_consulta < 0 THEN
        SET NEW.costo_consulta = 0;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `job_batches`
--

CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `mascota`
--

CREATE TABLE `mascota` (
  `id_mascota` int(11) NOT NULL,
  `nombre_mascota` varchar(45) NOT NULL,
  `especie` varchar(45) NOT NULL,
  `raza` varchar(45) NOT NULL,
  `sexo` varchar(20) NOT NULL,
  `fecha_de_nacimiento` date NOT NULL,
  `peso` decimal(10,2) NOT NULL,
  `color` varchar(45) NOT NULL,
  `estado_salud` varchar(100) NOT NULL,
  `tipo_sangre` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `mascota`
--

INSERT INTO `mascota` (`id_mascota`, `nombre_mascota`, `especie`, `raza`, `sexo`, `fecha_de_nacimiento`, `peso`, `color`, `estado_salud`, `tipo_sangre`) VALUES
(1, 'Rocky', 'Perro', 'Labrador', 'Macho', '2021-03-15', 28.50, 'Dorado', 'Saludable', 'DEA 1.1+'),
(2, 'Michi', 'Gato', 'Siames', 'Hembra', '2022-06-10', 4.20, 'Blanco y gris', 'Saludable', 'A'),
(3, 'Toby', 'Perro', 'Bulldog Frances', 'Macho', '2020-11-05', 12.00, 'Atigrado', 'En tratamiento', 'DEA 1.1-'),
(4, 'Luna', 'Gato', 'Persa', 'Hembra', '2023-01-20', 3.80, 'Blanco', 'Saludable', 'B'),
(5, 'Max', 'Perro', 'Golden Retriever', 'Macho', '2019-08-25', 32.00, 'Dorado', 'Saludable', 'DEA 1.1+');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2026_11_25_195747_create_pets_table', 1),
(5, '2026_12_03_200338_create_citas_table', 2),
(6, '2026_12_03_205903_create_vacunas_table', 3);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `motivo_cita`
--

CREATE TABLE `motivo_cita` (
  `id_motivo_cita` int(11) NOT NULL,
  `nombre_motivo` varchar(45) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `motivo_cita`
--

INSERT INTO `motivo_cita` (`id_motivo_cita`, `nombre_motivo`) VALUES
(1, 'Consulta general'),
(2, 'Vacunacion'),
(3, 'Cirugia'),
(4, 'Control post-operatorio'),
(5, 'Emergencia');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pets`
--

CREATE TABLE `pets` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `species` varchar(255) NOT NULL,
  `breed` varchar(255) DEFAULT NULL,
  `age` int(11) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `rol`
--

CREATE TABLE `rol` (
  `idrol` int(11) NOT NULL,
  `nombre_rol` varchar(45) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `rol`
--

INSERT INTO `rol` (`idrol`, `nombre_rol`) VALUES
(1, 'Administrador'),
(5, 'Auxiliar'),
(2, 'Cliente'),
(4, 'Recepcionista'),
(3, 'Veterinario');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `rol_usuario`
--

CREATE TABLE `rol_usuario` (
  `id_rol` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `rol_usuario`
--

INSERT INTO `rol_usuario` (`id_rol`, `id_usuario`) VALUES
(2, 1),
(2, 2),
(2, 3),
(3, 6),
(3, 7);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `users`
--

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `email_verified_at`, `password`, `remember_token`, `created_at`, `updated_at`) VALUES
(1, 'jordan', 'jordan@gmail.com', NULL, '$2y$12$YVi.AEEIGfsu8p4O4fK02.yvpWvVTRo9SHXi4xNPhobbMKWKVLWc6', NULL, '2026-12-03 06:29:08', '2026-12-03 06:29:08'),
(2, 'Edison  Dueñas', 'edison@gmail.com', NULL, '$2y$12$X62/PE1tj5.q8w.GKIMsQu1c3xN7A/T8lKdg5PJwPNhnXaEfWDOI.', NULL, '2026-12-05 05:13:07', '2026-12-05 05:13:07');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario`
--

CREATE TABLE `usuario` (
  `id_usuario` int(11) NOT NULL,
  `Tipo_documento` varchar(20) NOT NULL,
  `Num_documento` varchar(20) NOT NULL,
  `Correo` varchar(100) NOT NULL,
  `Contraseña` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `usuario`
--

INSERT INTO `usuario` (`id_usuario`, `Tipo_documento`, `Num_documento`, `Correo`, `Contraseña`) VALUES
(1, 'CC', '1001001001', 'ana.gomez@correo.com', 'clave123'),
(2, 'CC', '1002002002', 'carlos.perez@correo.com', 'clave123'),
(3, 'CC', '1003003003', 'laura.diaz@correo.com', 'clave123'),
(4, 'CC', '1004004004', 'mario.rojas@correo.com', 'clave123'),
(5, 'CC', '1005005005', 'sofia.lopez@correo.com', 'clave123'),
(6, 'CC', '2001001001', 'vet.andrea@correo.com', 'clave123'),
(7, 'CC', '2002002002', 'vet.felipe@correo.com', 'clave123'),
(8, 'CC', '2003003003', 'vet.natalia@correo.com', 'clave123'),
(9, 'CC', '2004004004', 'vet.jorge@correo.com', 'clave123'),
(10, 'CC', '2005005005', 'vet.paula@correo.com', 'clave123');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `vacuna`
--

CREATE TABLE `vacuna` (
  `id_vacuna` int(11) NOT NULL,
  `nombre` varchar(45) NOT NULL,
  `lote` varchar(45) NOT NULL,
  `descripcion` varchar(255) NOT NULL,
  `fecha_vencimiento` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `vacuna`
--

INSERT INTO `vacuna` (`id_vacuna`, `nombre`, `lote`, `descripcion`, `fecha_vencimiento`) VALUES
(1, 'Rabia', 'RAB2026A01', 'Previene la rabia en perros y gatos', '2027-06-15'),
(2, 'Parvovirus', 'PAR2026B02', 'Previene el parvovirus canino', '2027-08-20'),
(3, 'Moquillo Canino', 'MOC2026C03', 'Previene el moquillo en perros', '2027-05-10'),
(4, 'Triple Felina', 'TRF2026D04', 'Protege contra enfermedades virales en gatos', '2027-09-25'),
(5, 'Leucemia Felina', 'LEF2026E05', 'Previene la leucemia viral felina', '2027-11-30');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `vacunas`
--

CREATE TABLE `vacunas` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `mascota_nombre` varchar(255) NOT NULL,
  `vacuna` varchar(255) NOT NULL,
  `ultima_aplicacion` date NOT NULL,
  `proxima_dosis` date NOT NULL,
  `estado` varchar(30) NOT NULL DEFAULT 'Al día',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `vacunas`
--

INSERT INTO `vacunas` (`id`, `mascota_nombre`, `vacuna`, `ultima_aplicacion`, `proxima_dosis`, `estado`, `created_at`, `updated_at`) VALUES
(2, 'Max', 'Bordetella', '2025-12-19', '2026-12-29', 'Vencida', '2026-12-05 05:44:06', '2026-12-05 05:44:06'),
(3, 'Luna', 'Leucemia Felina', '2025-12-18', '2026-12-18', 'Por renovar', '2026-12-05 05:45:15', '2026-12-05 05:45:15'),
(4, 'Max', 'Rabia', '2026-01-18', '2027-01-18', 'Al día', '2026-12-05 05:46:14', '2026-12-05 05:46:14'),
(5, 'Max', 'Parvovirus', '2026-02-05', '2027-02-05', 'Al día', '2026-12-05 05:48:03', '2026-12-05 05:48:03'),
(6, 'Luna', 'Rabia', '2026-06-07', '2027-06-07', 'Al día', '2026-12-05 05:48:49', '2026-12-05 05:48:49'),
(7, 'Luna', 'Triple Felina', '2026-05-07', '2027-05-07', 'Al día', '2026-12-05 05:49:33', '2026-12-05 05:49:33'),
(8, 'Coco', 'Mixomatosis', '2026-09-05', '2027-09-05', 'Al día', '2026-12-05 05:50:04', '2026-12-05 05:50:04'),
(9, 'Coco', 'Hemorragia', '2026-06-05', '2027-06-05', 'Al día', '2026-12-05 05:50:35', '2026-12-05 05:50:35');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `veterinario`
--

CREATE TABLE `veterinario` (
  `id_veterinario` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `num_tprofecional` varchar(30) NOT NULL,
  `especialidad` varchar(50) NOT NULL,
  `estado` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `veterinario`
--

INSERT INTO `veterinario` (`id_veterinario`, `id_usuario`, `nombre`, `num_tprofecional`, `especialidad`, `estado`) VALUES
(1, 6, 'Andrea Martinez', 'TP-1001', 'Medicina general', 'Activo'),
(2, 7, 'Felipe Sanchez', 'TP-1002', 'Cirugia', 'Activo'),
(3, 8, 'Natalia Torres', 'TP-1003', 'Dermatologia', 'Activo'),
(4, 9, 'Jorge Ramirez', 'TP-1004', 'Cardiologia', 'Activo'),
(5, 10, 'Paula Castro', 'TP-1005', 'Odontologia', 'Activo');

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `alergias`
--
ALTER TABLE `alergias`
  ADD PRIMARY KEY (`id_alergia`),
  ADD KEY `IDX_Alergia_Mascota` (`id_mascota`);

--
-- Indices de la tabla `aplicacion_vacuna`
--
ALTER TABLE `aplicacion_vacuna`
  ADD PRIMARY KEY (`id_aplicacion_vacuna`),
  ADD KEY `IDX_Aplicacion_Mascota` (`id_mascota`),
  ADD KEY `IDX_Aplicacion_Vacuna` (`id_vacuna`),
  ADD KEY `IDX_Aplicacion_Veterinario` (`id_veterinario`);

--
-- Indices de la tabla `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`);

--
-- Indices de la tabla `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`);

--
-- Indices de la tabla `cita`
--
ALTER TABLE `cita`
  ADD PRIMARY KEY (`id_cita`),
  ADD KEY `IDX_Cita_Motivo` (`id_motivo_cita`),
  ADD KEY `IDX_Cita_Cliente` (`id_cliente`),
  ADD KEY `IDX_Cita_Mascota` (`id_mascota`),
  ADD KEY `IDX_Cita_Veterinario` (`id_veterinario`);

--
-- Indices de la tabla `citas`
--
ALTER TABLE `citas`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `cliente`
--
ALTER TABLE `cliente`
  ADD PRIMARY KEY (`id_cliente`),
  ADD UNIQUE KEY `UK_Cliente_Usuario` (`id_usuario`),
  ADD KEY `IDX_Cliente_Usuario` (`id_usuario`);

--
-- Indices de la tabla `cliente_mascota`
--
ALTER TABLE `cliente_mascota`
  ADD PRIMARY KEY (`id_cliente`,`id_mascota`),
  ADD KEY `FK_ClienteMascota_Mascota` (`id_mascota`);

--
-- Indices de la tabla `estado`
--
ALTER TABLE `estado`
  ADD PRIMARY KEY (`id_estado`),
  ADD KEY `IDX_Estado_Usuario` (`id_usuario`);

--
-- Indices de la tabla `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`);

--
-- Indices de la tabla `historia_clinica`
--
ALTER TABLE `historia_clinica`
  ADD PRIMARY KEY (`id_historia_clinica`),
  ADD KEY `IDX_Historia_Cita` (`id_cita`);

--
-- Indices de la tabla `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Indices de la tabla `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `mascota`
--
ALTER TABLE `mascota`
  ADD PRIMARY KEY (`id_mascota`);

--
-- Indices de la tabla `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `motivo_cita`
--
ALTER TABLE `motivo_cita`
  ADD PRIMARY KEY (`id_motivo_cita`);

--
-- Indices de la tabla `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Indices de la tabla `pets`
--
ALTER TABLE `pets`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `rol`
--
ALTER TABLE `rol`
  ADD PRIMARY KEY (`idrol`),
  ADD UNIQUE KEY `UK_Rol_Nombre` (`nombre_rol`);

--
-- Indices de la tabla `rol_usuario`
--
ALTER TABLE `rol_usuario`
  ADD PRIMARY KEY (`id_rol`,`id_usuario`),
  ADD KEY `FK_RolUsuario_Usuario` (`id_usuario`);

--
-- Indices de la tabla `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indices de la tabla `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_email_unique` (`email`);

--
-- Indices de la tabla `usuario`
--
ALTER TABLE `usuario`
  ADD PRIMARY KEY (`id_usuario`),
  ADD UNIQUE KEY `UK_Usuario_NumDocumento` (`Num_documento`),
  ADD UNIQUE KEY `UK_Usuario_Correo` (`Correo`);

--
-- Indices de la tabla `vacuna`
--
ALTER TABLE `vacuna`
  ADD PRIMARY KEY (`id_vacuna`);

--
-- Indices de la tabla `vacunas`
--
ALTER TABLE `vacunas`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `veterinario`
--
ALTER TABLE `veterinario`
  ADD PRIMARY KEY (`id_veterinario`),
  ADD UNIQUE KEY `UK_Veterinario_Usuario` (`id_usuario`),
  ADD UNIQUE KEY `UK_Veterinario_Tarjeta` (`num_tprofecional`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `alergias`
--
ALTER TABLE `alergias`
  MODIFY `id_alergia` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `aplicacion_vacuna`
--
ALTER TABLE `aplicacion_vacuna`
  MODIFY `id_aplicacion_vacuna` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `cita`
--
ALTER TABLE `cita`
  MODIFY `id_cita` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `citas`
--
ALTER TABLE `citas`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT de la tabla `cliente`
--
ALTER TABLE `cliente`
  MODIFY `id_cliente` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `estado`
--
ALTER TABLE `estado`
  MODIFY `id_estado` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `historia_clinica`
--
ALTER TABLE `historia_clinica`
  MODIFY `id_historia_clinica` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `mascota`
--
ALTER TABLE `mascota`
  MODIFY `id_mascota` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `motivo_cita`
--
ALTER TABLE `motivo_cita`
  MODIFY `id_motivo_cita` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `pets`
--
ALTER TABLE `pets`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `rol`
--
ALTER TABLE `rol`
  MODIFY `idrol` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `usuario`
--
ALTER TABLE `usuario`
  MODIFY `id_usuario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `vacuna`
--
ALTER TABLE `vacuna`
  MODIFY `id_vacuna` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `vacunas`
--
ALTER TABLE `vacunas`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT de la tabla `veterinario`
--
ALTER TABLE `veterinario`
  MODIFY `id_veterinario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `alergias`
--
ALTER TABLE `alergias`
  ADD CONSTRAINT `FK_Alergia_Mascota` FOREIGN KEY (`id_mascota`) REFERENCES `mascota` (`id_mascota`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `aplicacion_vacuna`
--
ALTER TABLE `aplicacion_vacuna`
  ADD CONSTRAINT `FK_Aplicacion_Mascota` FOREIGN KEY (`id_mascota`) REFERENCES `mascota` (`id_mascota`),
  ADD CONSTRAINT `FK_Aplicacion_Vacuna` FOREIGN KEY (`id_vacuna`) REFERENCES `vacuna` (`id_vacuna`),
  ADD CONSTRAINT `FK_Aplicacion_Veterinario` FOREIGN KEY (`id_veterinario`) REFERENCES `veterinario` (`id_veterinario`);

--
-- Filtros para la tabla `cita`
--
ALTER TABLE `cita`
  ADD CONSTRAINT `FK_Cita_Cliente` FOREIGN KEY (`id_cliente`) REFERENCES `cliente` (`id_cliente`),
  ADD CONSTRAINT `FK_Cita_Mascota` FOREIGN KEY (`id_mascota`) REFERENCES `mascota` (`id_mascota`),
  ADD CONSTRAINT `FK_Cita_Motivo` FOREIGN KEY (`id_motivo_cita`) REFERENCES `motivo_cita` (`id_motivo_cita`),
  ADD CONSTRAINT `FK_Cita_Veterinario` FOREIGN KEY (`id_veterinario`) REFERENCES `veterinario` (`id_veterinario`);

--
-- Filtros para la tabla `cliente`
--
ALTER TABLE `cliente`
  ADD CONSTRAINT `FK_Cliente_Usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`);

--
-- Filtros para la tabla `cliente_mascota`
--
ALTER TABLE `cliente_mascota`
  ADD CONSTRAINT `FK_ClienteMascota_Cliente` FOREIGN KEY (`id_cliente`) REFERENCES `cliente` (`id_cliente`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `FK_ClienteMascota_Mascota` FOREIGN KEY (`id_mascota`) REFERENCES `mascota` (`id_mascota`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `estado`
--
ALTER TABLE `estado`
  ADD CONSTRAINT `FK_Estado_Usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`);

--
-- Filtros para la tabla `historia_clinica`
--
ALTER TABLE `historia_clinica`
  ADD CONSTRAINT `FK_Historia_Cita` FOREIGN KEY (`id_cita`) REFERENCES `cita` (`id_cita`);

--
-- Filtros para la tabla `rol_usuario`
--
ALTER TABLE `rol_usuario`
  ADD CONSTRAINT `FK_RolUsuario_Rol` FOREIGN KEY (`id_rol`) REFERENCES `rol` (`idrol`),
  ADD CONSTRAINT `FK_RolUsuario_Usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`);

--
-- Filtros para la tabla `veterinario`
--
ALTER TABLE `veterinario`
  ADD CONSTRAINT `FK_Veterinario_Usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
