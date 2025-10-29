
-- 1 CREACIÓN DE USUARIOS


-- Usuario Administrador del sistema
CREATE USER 'admin'@'localhost' IDENTIFIED BY 'Admin123*';

-- Usuario Cajero: registra ventas y pedidos
CREATE USER 'cajero'@'localhost' IDENTIFIED BY 'Cajero123*';

-- Usuario Analista: genera reportes y consultas
CREATE USER 'analista'@'localhost' IDENTIFIED BY 'Analista123*';

-- Usuario Desarrollador: pruebas y mantenimiento
CREATE USER 'desarrollador'@'localhost' IDENTIFIED BY 'Dev123*';


-- 2 ASIGNACIÓN DE PERMISOS SEGÚN RESPONSABILIDAD
-- ----------------------------------------------------------

-- ADMIN: permisos totales y de replicación
GRANT ALL PRIVILEGES ON *.* TO 'admin'@'localhost' WITH GRANT OPTION;
GRANT REPLICATION SLAVE, REPLICATION CLIENT ON *.* TO 'admin'@'localhost';

-- CAJERO: permisos sobre tablas de ventas y consultas limitadas
GRANT SELECT, INSERT, UPDATE ON ecommerce_zapatos.pedido TO 'cajero'@'localhost';
GRANT SELECT, INSERT, UPDATE ON ecommerce_zapatos.detalle_pedido TO 'cajero'@'localhost';
GRANT SELECT, INSERT, UPDATE ON ecommerce_zapatos.factura TO 'cajero'@'localhost';

GRANT SELECT ON ecommerce_zapatos.cliente TO 'cajero'@'localhost';
GRANT SELECT ON ecommerce_zapatos.producto TO 'cajero'@'localhost';
GRANT SELECT ON ecommerce_zapatos.presentacion TO 'cajero'@'localhost';
GRANT SELECT ON ecommerce_zapatos.combo TO 'cajero'@'localhost';

--  ANALISTA: permisos para lectura y reportes
GRANT SELECT, SHOW VIEW, SHOW TABLES ON ecommerce_zapatos.* TO 'analista'@'localhost';
GRANT EXECUTE ON FUNCTION ecommerce_zapatos.* TO 'analista'@'localhost';

-- DESARROLLADOR: permisos técnicos
GRANT CREATE TEMPORARY TABLES, LOCK TABLES, ALTER, DROP, INDEX ON ecommerce_zapatos.* TO 'desarrollador'@'localhost';


-- 3 LIMITAR CONSULTAS POR HORA (excepto desarrollador)
-- ----------------------------------------------------------
-- Solo aplica a los usuarios comunes *

ALTER USER 'admin'@'localhost' WITH MAX_QUERIES_PER_HOUR 50;
ALTER USER 'cajero'@'localhost' WITH MAX_QUERIES_PER_HOUR 50;
ALTER USER 'analista'@'localhost' WITH MAX_QUERIES_PER_HOUR 50;

-- Desarrollador sin límite
ALTER USER 'desarrollador'@'localhost' WITH MAX_QUERIES_PER_HOUR 0;


-- 4 PERMISOS PARA EJECUTAR PROCEDIMIENTOS Y FUNCIONES
-- ----------------------------------------------------------

-- Ejemplo: Procedimiento para que el cajero pueda ver sus pedidos
DELIMITER //
CREATE PROCEDURE ecommerce_zapatos.sp_VerPedidosPorUsuario(IN id_usuario INT)
BEGIN
    SELECT p.id_pedido, p.fecha, p.total
    FROM pedido p
    WHERE p.id_usuario_fk = id_usuario;
END //
DELIMITER ;

-- Dar permiso al cajero para ejecutar este procedimiento
GRANT EXECUTE ON PROCEDURE ecommerce_zapatos.sp_VerPedidosPorUsuario TO 'cajero'@'localhost';


-- Ejemplo: Función para calcular total mensual
DELIMITER //
CREATE FUNCTION ecommerce_zapatos.fn_TotalMensual(anio INT, mes INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE total DECIMAL(10,2);
    SELECT IFNULL(SUM(total), 0)
    INTO total
    FROM factura
    WHERE YEAR(fecha) = anio AND MONTH(fecha) = mes;
    RETURN total;
END //
DELIMITER ;

-- Dar permiso a analista y admin para ejecutar la función
GRANT EXECUTE ON FUNCTION ecommerce_zapatos.fn_TotalMensual TO 'analista'@'localhost';
GRANT EXECUTE ON FUNCTION ecommerce_zapatos.fn_TotalMensual TO 'admin'@'localhost';
