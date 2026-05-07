
DROP TABLE DEPARTAMENTO CASCADE CONSTRAINTS;
CREATE TABLE DEPARTAMENTO (
       Numero_D         NUMBER(2),
       Nombre_D         VARCHAR2(25),
       NSS_Gerente       VARCHAR2(10),
       CONSTRAINT PK_DEPT PRIMARY KEY (Numero_D)
       );

DROP TABLE PROYECTO CASCADE CONSTRAINTS;
CREATE TABLE PROYECTO (
       Cod_P         VARCHAR2(9),
       Nombre_P         VARCHAR2(60),
       Lugar_P          VARCHAR2(30),
       Num_Dep        NUMBER(2),
       CONSTRAINT PK_PROYECTO PRIMARY KEY (Cod_P),
       CONSTRAINT FK_PROY_DEPARTAMENTO
                  FOREIGN KEY (Num_Dep) REFERENCES DEPARTAMENTO(Numero_D)
       );

DROP TABLE EMPLEADO CASCADE CONSTRAINTS;
CREATE TABLE EMPLEADO (
       NSS            VARCHAR2(10),
       Nombre         VARCHAR2(25),
       Apellidos      VARCHAR2(25),
       NSS_Supervisor VARCHAR2(10),
       Fecha_Nac      DATE,
       Direccion      VARCHAR2(30),
       Ciudad         VARCHAR2(15),
       Sexo           VARCHAR2(1),
       Num_Dep        NUMBER(2),
       Salario        NUMBER(6),
       CONSTRAINT PK_EMPLEADOS PRIMARY KEY (NSS),
       CONSTRAINT FK_EMP_SUPERVISOR
                  FOREIGN KEY (NSS_Supervisor) REFERENCES EMPLEADO(NSS),
       CONSTRAINT FK_EMP_DEPARPATAMENTO
                  FOREIGN KEY (Num_Dep) REFERENCES DEPARTAMENTO(Numero_D)
       );

ALTER TABLE DEPARTAMENTO ADD CONSTRAINT FK_DEPT_EMPLEADO
      FOREIGN KEY (NSS_Gerente) REFERENCES EMPLEADO(NSS);

DROP TABLE FAMILIAR CASCADE CONSTRAINTS;
CREATE TABLE FAMILIAR(
       NSSE        VARCHAR2(10),
       Nombre         VARCHAR2(30),
       Sexo           VARCHAR2(1),
       Parentesco     VARCHAR2(10),
       CONSTRAINT PK_FAMILIAR PRIMARY KEY (NSSE,Nombre),
       CONSTRAINT FK_FAMILIAR_EMPLEADO
                  FOREIGN KEY (NSSE) REFERENCES EMPLEADO(NSS)
       );

DROP TABLE TRABAJA_EN CASCADE CONSTRAINTS;
CREATE TABLE TRABAJA_EN(
       NSS_E          VARCHAR2(10),
       Cod_Proy         VARCHAR2(9),
       Horas            NUMBER(4),
       CONSTRAINT PK_TRABAJA_EN PRIMARY KEY (NSS_E,Cod_Proy),
       CONSTRAINT FK_TRABAJA_EN_EMEPLEADO
                  FOREIGN KEY (NSS_E) REFERENCES EMPLEADO(NSS)
       );

-- INSERCI N DE DATOS

-- TABLA EMPLEADOS sin el departamento
-- He incluido un campo ciudad para las consultas 7 y 8 
INSERT INTO EMPLEADO (NSS, Nombre, Apellidos, NSS_Supervisor, Fecha_Nac,
       Direccion, Ciudad, Sexo, Salario) VALUES ('28/123456',
       'JUAN','JIMENEZ JUAREZ',NULL,to_date('12/12/1945','DD/MM/YYYY'),'RUE del Percebe', 'Madrid', 'H',2800);
INSERT INTO EMPLEADO (NSS, Nombre, Apellidos, NSS_Supervisor, Fecha_Nac,
       Direccion, Ciudad, Sexo, Salario) VALUES ('28/342139',
       'MAR A','Silvano','28/123456',to_date('12/12/1975','DD/MM/YYYY'),'Calle del Pez','M stoles', 'M',850);
INSERT INTO EMPLEADO (NSS, Nombre, Apellidos, NSS_Supervisor, Fecha_Nac,
       Direccion, Ciudad, Sexo, Salario) VALUES ('28/999999',
       'RA L','RUEDA ROMERO','28/123456',to_date('23/07/1968','DD/MM/YYYY'),'Calle Echegaray','M stoles','H',1500);
INSERT INTO EMPLEADO (NSS, Nombre, Apellidos, NSS_Supervisor, Fecha_Nac,
       Direccion, Ciudad, Sexo, Salario) VALUES ('28/000001',
       'VER NICA','VIERA V ZQUEZ','28/342139',to_date('18/03/1980','DD/MM/YYYY'),'Plaza de Espa a','Moriles','M',700);
INSERT INTO EMPLEADO (NSS, Nombre, Apellidos, NSS_Supervisor, Fecha_Nac,
       Direccion, Ciudad, Sexo, Salario) VALUES ('28/000010',
       'LUIS','VIERA VIERA','28/000001',to_date('19/07/1970','DD/MM/YYYY'),'Plaza del Rey','Madrid','H',3050);
INSERT INTO EMPLEADO (NSS, Nombre, Apellidos, NSS_Supervisor, Fecha_Nac,
       Direccion, Ciudad, Sexo, Salario) VALUES ('28/000020',
       'ANTONIO','V ZQUEZ VIERA','28/000010',to_date('12/06/1967','DD/MM/YYYY'),'Calle Europa','Barcelona','H',3100);
INSERT INTO EMPLEADO (NSS, Nombre, Apellidos, NSS_Supervisor, Fecha_Nac,
       Direccion, Ciudad, Sexo, Salario) VALUES ('28/000030',
       'JES S','VIERA L PEZ','28/000010',to_date('11/12/1956','DD/MM/YYYY'),'Avenida Espa a','Valencia','H',2500);
INSERT INTO EMPLEADO (NSS, Nombre, Apellidos, NSS_Supervisor, Fecha_Nac,
       Direccion, Ciudad, Sexo, Salario) VALUES ('28/000040',
       'MARIA','VIERA JIM NEZ','28/000010',to_date('28/10/1981','DD/MM/YYYY'),'Plaza de la Constituci n','Sevilla','M',3100);
INSERT INTO EMPLEADO (NSS, Nombre, Apellidos, NSS_Supervisor, Fecha_Nac,
       Direccion, Ciudad, Sexo, Salario) VALUES ('28/000050',
       'ANA','VIERA GARC A','28/000010',to_date('23/04/1989','DD/MM/YYYY'),'Calle Mayor','Bilbao','M',3100);
-- TABLA DEPARTAMENTO
INSERT INTO DEPARTAMENTO (Numero_D, Nombre_D, NSS_Gerente) VALUES
(5, 'Investigaci n', '28/123456');
INSERT INTO DEPARTAMENTO (Numero_D, Nombre_D, NSS_Gerente) VALUES
(2, 'An lisis', '28/123456');
INSERT INTO DEPARTAMENTO (Numero_D, Nombre_D, NSS_Gerente) VALUES
(1, 'Direcci n', '28/342139');
SELECT * FROM DEPARTAMENTO;
-- Actualizo los departamentos a los que pertenecen los empleados
UPDATE EMPLEADO
SET Num_Dep= 1 WHERE NSS='28/123456';
UPDATE EMPLEADO
SET Num_Dep= 5 WHERE NSS='28/342139';
UPDATE EMPLEADO
SET Num_Dep= 5 WHERE NSS='28/999999';
UPDATE EMPLEADO
SET Num_Dep= 2 WHERE NSS='28/000001';
UPDATE EMPLEADO
SET Num_Dep= 1 WHERE NSS='28/000010';
UPDATE EMPLEADO
SET Num_Dep= 1 WHERE NSS='28/000020';
UPDATE EMPLEADO
SET Num_Dep= 1 WHERE NSS='28/000030';
UPDATE EMPLEADO
SET Num_Dep= 1 WHERE NSS='28/000040';
UPDATE EMPLEADO
SET Num_Dep= 1 WHERE NSS='28/000050';


-- TABLA PROYECTO
INSERT INTO PROYECTO (Cod_P, Nombre_P, Lugar_P, Num_Dep) VALUES( '123456789', 'WEB
Ayuntamiento', 'MADRID',5);
INSERT INTO PROYECTO (Cod_P, Nombre_P, Lugar_P, Num_Dep) VALUES( '123000000', 'WEB
Ministerio', 'MADRID',5);
INSERT INTO PROYECTO (Cod_P, Nombre_P, Lugar_P, Num_Dep) VALUES( '999999999', 'ERP
VIPS', 'MADRID',2);
INSERT INTO PROYECTO (Cod_P, Nombre_P, Lugar_P, Num_Dep) VALUES( '777777777',
'PRESUPUESTO HOTEL SANS', 'BARCELONA',1);
-- TABLA FAMILIAR
INSERT INTO FAMILIAR(NSSE, Nombre, Sexo, Parentesco) VALUES
('28/123456', 'JUAN', 'H', 'HIJO');
INSERT INTO FAMILIAR(NSSE, Nombre, Sexo, Parentesco) VALUES
('28/123456', 'JUANITA', 'M', 'HIJA');
INSERT INTO FAMILIAR(NSSE, Nombre, Sexo, Parentesco) VALUES
('28/123456', 'JUANA', 'M', 'MUJER');
-- TABLA TRABAJA_EN
INSERT INTO TRABAJA_EN (NSS_E, Cod_Proy, Horas) VALUES
('28/123456', '123456789',100);
INSERT INTO TRABAJA_EN (NSS_E, Cod_Proy, Horas) VALUES
('28/342139', '123456789',100);
INSERT INTO TRABAJA_EN (NSS_E, Cod_Proy, Horas) VALUES
('28/342139', '123000000',100);
INSERT INTO TRABAJA_EN (NSS_E, Cod_Proy, Horas) VALUES
('28/342139', '999999999',150);
INSERT INTO TRABAJA_EN (NSS_E, Cod_Proy, Horas) VALUES
('28/999999', '123456789',300);
INSERT INTO TRABAJA_EN (NSS_E, Cod_Proy, Horas) VALUES
('28/999999', '999999999',350);
INSERT INTO TRABAJA_EN (NSS_E, Cod_Proy, Horas) VALUES
('28/000001', '777777777',200);

select * from empleado;

-- 1. Obtener todas las combinaciones de empleados y departamentos.
SELECT * FROM EMPLEADO, DEPARTAMENTO;
-- 2. Obtener todas las combinaciones de NSS de empleados y nombres de departamento.
SELECT e.NSS, d.nombre_D FROM EMPLEADO e, DEPARTAMENTO d;
-- 3. Seleccionar el salario de cada uno de los empleados.
SELECT salario FROM EMPLEADO;
-- 4. Seleccionar los distintos salarios que cobran los empleados.
SELECT DISTINCT salario FROM EMPLEADO;
-- 5. Obtener todos los empleados del departamento 5.
SELECT * FROM EMPLEADO WHERE Num_Dep=5;
-- 6. Seleccionar los empleados del departamento de 'Investigaci n' y la informaci n de este departamento.
SELECT e.*, d.* FROM EMPLEADO e, DEPARTAMENTO d
WHERE d.Numero_D=e.Num_Dep
AND d.nombre_D='Investigaci n';
-- 7. Nombre y Apellidos de los empleados de M stoles.
SELECT Nombre, Apellidos FROM EMPLEADO
WHERE Ciudad='M stoles'; 
--Otra opci n
SELECT Nombre, Apellidos FROM EMPLEADO
WHERE Ciudad LIKE '%M stoles%';
-- 8. Nombre y Apellidos de los empleados que vivan en una ciudad
-- que empiece por 'M' y termine por 'les'.
SELECT Nombre, Apellidos FROM EMPLEADO
WHERE Ciudad LIKE 'M%les';
-- 9. Nombre del departamento, nombre y Apellidos de los empleados ordenados
-- descendentemente por nombre de departamento y ascendentemente por apellidos.
SELECT D.Nombre_D, E.Nombre, E.Apellidos
FROM DEPARTAMENTO D, EMPLEADO E
WHERE D.Numero_D = E.Num_Dep
ORDER BY D.Nombre_D DESC, E.Apellidos ASC;
-- 10. NSS de los empleados del departamento 1, 2 o 3.
SELECT NSS FROM EMPLEADO
WHERE Num_Dep IN (1,2,3);
-- 11. Nombre y  apellidos de los empleados que tengan un salario desconocido.
SELECT Nombre, Apellidos FROM EMPLEADO
WHERE Salario IS NULL;
-- 12. Nombre y  Apellidos de los empleados junto con el nombre 
-- y Apellidos de su supervisor.
SELECT e.Nombre, e.Apellidos, sup.Nombre, sup.Apellidos
FROM EMPLEADO e, EMPLEADO sup
WHERE e.NSS_Supervisor=sup.NSS;
-- 13. Obtener el total de los salarios, el salario m ximo, 
-- el salario m nimo y la media del salario de todos los empleados.
SELECT SUM(salario) TOTAL, MAX (salario), MIN (salario), AVG (salario)
FROM EMPLEADO;
-- 14. Obtener el total de los salarios, el salario m ximo, el salario m nimo 
-- y la media del salario de los empleados del departamento de 'Investigaci n'.
SELECT SUM (Salario), MAX (Salario), MIN (Salario), AVG(Salario)
FROM EMPLEADO e, DEPARTAMENTO d
WHERE e.Num_Dep=d.Numero_D
AND d.Nombre_D='Investigaci n';
-- 15. N mero de empleados que tiene el departamento de 'Investigaci n'.
SELECT COUNT (e.NSS)
FROM EMPLEADO e, DEPARTAMENTO d
WHERE e.Num_Dep=d.Numero_D
AND d.Nombre_D='Investigaci n';
-- 16. N mero de salarios diferentes en la empresa.
SELECT COUNT (DISTINCT Salario) FROM EMPLEADO;
SELECT * FROM TRABAJA_eN;
SELECT COUNT(*) FROM
(SELECT SALARIO 
FROM EMPLEADO
GROUP BY sALARIO);
-- 17. Seleccionar los NSS de los empleados que trabajan en el mismo proyecto
-- y con las mismas horas de trabajo que el empleado con NSS='28/342139'.
SELECT DISTINCT NSS_E FROM TRABAJA_EN
WHERE (Cod_Proy, Horas) IN
(SELECT Cod_Proy, Horas FROM TRABAJA_EN
WHERE NSS_E ='28/342139')
AND NSS_E<>'28/342139';

SELECT DISTINCT T1.NSS_E
FROM TRABAJA_EN T1, TRABAJA_EN T2
WHERE T1.Cod_Proy=T2.Cod_Proy
AND T1.Horas=T2.Horas
AND T2.NSS_E ='28/342139'
AND T1.NSS_E<>'28/342139';
-- 18. NSS, nombre y Apellidos de los empleados que no tienen
-- familiares dependientes de  l.
SELECT NSS, Nombre, Apellidos FROM EMPLEADO
WHERE NSS NOT IN (SELECT NSSE FROM FAMILIAR);

SELECT e.NSS, e.Nombre, e.Apellidos FROM EMPLEADO e
WHERE NOT EXISTS (SELECT * FROM FAMILIAR f WHERE f.NSSE=e.NSS);
-- 19. Nombre y  Apellidos de los empleados que tengan 2 o m s familiares a su cargo.
SELECT e.Nombre, e.Apellidos
FROM EMPLEADO e
WHERE 	(SELECT COUNT(*) FROM FAMILIAR f
		WHERE f.NSSE=e.NSS)>=2;
    
SELECT e.Nombre, e.Apellidos
FROM EMPLEADO e
WHERE NSS IN	(SELECT NSSE 
              FROM FAMILIAR 
              group by NSSE 
              having count(*)>=2);
--20. Por cada departamento que tenga m s de 5 empleados, obtener el nombre de 
-- departamento y el n mero de empleados que ganan m s de 3000 euros.
SELECT d.Nombre_D, COUNT (*)
FROM DEPARTAMENTO d, EMPLEADO e
WHERE d.Numero_D=e.Num_Dep
AND e.Salario>3000
AND d.Numero_D IN
(SELECT Num_Dep FROM EMPLEADO
GROUP BY Num_Dep
HAVING  COUNT (*) >5 )
GROUP BY d.Nombre_D;


-- 21. Nombre y Apellidos de los empleados que tengan un salario mayor que 
-- cualquiera de los empleados del departamento 5.
SELECT Nombre, Apellidos FROM EMPLEADO
WHERE Salario > ALL (SELECT Salario FROM EMPLEADO WHERE Num_Dep=5);

SELECT Nombre, Apellidos FROM EMPLEADO
WHERE Salario > (SELECT MAX(Salario) FROM EMPLEADO WHERE Num_Dep=5);
-- 22. Nombre y Apellidos de los empleados que tienen familiares que tienen 
-- el mismo nombre y sexo que  l. 	(select anidada, combinaci n y  exists)
SELECT Nombre, Apellidos FROM EMPLEADO e
WHERE (NSS, Nombre, Sexo) IN
	(SELECT NSSE, Nombre, Sexo FROM FAMILIAR) ;

SELECT e.Nombre, e.Apellidos FROM EMPLEADO e, FAMILIAR f
WHERE e.NSS=f.NSSE
AND e.Nombre=f.Nombre
AND e.Sexo=f.Sexo;

SELECT e.Nombre, e.Apellidos FROM EMPLEADO e
WHERE EXISTS (SELECT * FROM FAMILIAR f
		WHERE e.NSS=f.NSSE
		AND e.Nombre=f.Nombre
		AND e.Sexo=f.Sexo);
-- 23. Nombre de todos los empleados que trabajan en todos los proyectos del departamento 5.


SELECT Nombre 
FROM EMPLEADO 
WHERE NSS NOT IN
(SELECT NSS FROM
(
  SELECT * FROM
    (SELECT NSS 
    FROM EMPLEADO)
    ,
    (SELECT COD_P
    FROM PROYECTO
    WHERE NUM_DEP=5)
  MINUS
  SELECT NSS_E, COD_PROY 
  FROM TRABAJA_EN
));


-- 24. Lista de todos los c digos de los proyectos en los que participa un
-- empleado que se apellide Silvano bien como trabajador o como gerente del 
-- departamento al que pertenece el proyecto.
(SELECT p.Cod_P
FROM PROYECTO p, DEPARTAMENTO d, EMPLEADO e
WHERE p.Num_Dep=D.Numero_D
AND D.NSS_Gerente=e.NSS
AND e.Apellidos='Silvano')
UNION
(SELECT t.Cod_Proy
FROM TRABAJA_EN t, EMPLEADO e
WHERE e.NSS=t.NSS_E
AND e.Apellidos='Silvano');

SELECT DISTINCT Cod_P
FROM PROYECTO
WHERE Cod_P IN
	(SELECT p.Cod_P
	FROM PROYECTO p, DEPARTAMENTO d, EMPLEADO e
	WHERE p.Num_Dep=D.Numero_D
	AND D.NSS_Gerente=e.NSS
	AND e.Apellidos='Silvano')
OR Cod_P IN
	(SELECT t.Cod_Proy
	FROM TRABAJA_EN t, EMPLEADO e
	WHERE e.NSS=t.NSS_E
	AND e.Apellidos='Silvano');



commit;