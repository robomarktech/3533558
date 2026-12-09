-- SENA | Guia 2 | Ficha 3533558 | Mario Alexander Perez Sandoval
-- ClassicModels (SQLite). Consultas reconstruidas segun la guia y la practica.
-- 1. Total de empleados
SELECT COUNT(*) AS total_empleados FROM employees;
-- 2. Clientes por pais
SELECT country, COUNT(*) AS total_clientes FROM customers GROUP BY country ORDER BY total_clientes DESC;
-- 3. MSRP maximo y minimo
SELECT MAX(MSRP) AS precio_maximo, MIN(MSRP) AS precio_minimo FROM products;
-- 4. Mayor pago
SELECT MAX(amount) AS pago_maximo FROM payments;
-- 5. Primer pedido
SELECT MIN(orderDate) AS primer_pedido FROM orders;
-- 6. Promedio de unidades por linea
SELECT AVG(quantityOrdered) AS promedio_unidades FROM orderdetails;
-- 7. Clientes alfabeticamente
SELECT * FROM customers ORDER BY customerName ASC;
-- 8. Precios por linea (buyPrice, criterio utilizado en clase)
SELECT productLine, MIN(buyPrice) AS minimo, MAX(buyPrice) AS maximo, AVG(buyPrice) AS promedio
FROM products GROUP BY productLine HAVING AVG(buyPrice)>45 ORDER BY promedio DESC;
-- 9. Clientes recurrentes
SELECT customerNumber, COUNT(*) AS cantidad_pagos, SUM(amount) AS total, AVG(amount) AS promedio, MAX(amount) AS maximo, MIN(amount) AS minimo
FROM payments GROUP BY customerNumber HAVING COUNT(*)>2 ORDER BY total DESC;
-- 10. Ordenes mayoristas
SELECT orderNumber, COUNT(DISTINCT productCode) AS tipos_productos, SUM(quantityOrdered) AS unidades, AVG(priceEach) AS promedio, MAX(priceEach) AS maximo, MIN(priceEach) AS minimo
FROM orderdetails GROUP BY orderNumber HAVING SUM(quantityOrdered)>500 ORDER BY unidades DESC;
-- 11. Productos sin ventas registradas
SELECT p.productCode, p.productName FROM products p LEFT JOIN orderdetails o ON p.productCode=o.productCode WHERE o.productCode IS NULL;
-- 12. Clientes sin pagos
SELECT c.customerNumber, c.customerName FROM customers c LEFT JOIN payments p ON c.customerNumber=p.customerNumber WHERE p.customerNumber IS NULL;
-- 13. Detalle de factura
SELECT o.orderNumber, o.orderDate, p.productName, d.quantityOrdered, d.priceEach FROM orders o INNER JOIN orderdetails d ON o.orderNumber=d.orderNumber INNER JOIN products p ON d.productCode=p.productCode;
-- 14. Combinaciones de categoria y ciudad
SELECT p.productLine, o.city FROM productlines p CROSS JOIN offices o;
-- 15. Ordenes enviadas, cliente y oficina
SELECT o.orderNumber, c.customerName, f.city FROM orders o INNER JOIN customers c ON o.customerNumber=c.customerNumber INNER JOIN employees e ON c.salesRepEmployeeNumber=e.employeeNumber INNER JOIN offices f ON e.officeCode=f.officeCode WHERE o.status='Shipped';
