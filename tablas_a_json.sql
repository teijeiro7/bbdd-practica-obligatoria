-- 1. Tabla EMPLEADO (Array JSON)
COPY (
    SELECT json_agg(row_to_json(empleado)) 
    FROM empleado
) TO 'C:/temp/empleados.json';

-- 2. Tabla DEPARTAMENTO
COPY (
    SELECT json_agg(row_to_json(departamento)) 
    FROM departamento
) TO 'C:/temp/departamentos.json';

-- 3. Tabla PROYECTO
COPY (
    SELECT json_agg(row_to_json(proyecto)) 
    FROM proyecto
) TO 'C:/temp/proyectos.json';

-- 4. Tabla TRABAJA_EN
COPY (
    SELECT json_agg(row_to_json(trabaja_en)) 
    FROM trabaja_en
) TO 'C:/temp/trabaja_en.json';