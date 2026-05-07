# PRÁCTICA OBLIGATORIA - Tecnologías de las Bases de Datos

> **Asignatura:** Tecnologías de las Bases de Datos  
> **Bloque:** 3  
> **Peso:** 10% de la nota final  
> **Fecha límite:** 26 de mayo (día del examen de convocatoria ordinaria)  
> **Entrega:** Subir a AV (se habilitará entrega en sección del Bloque 3) - memoria + ficheros JSON + código  
> **Modalidad:** Individual o por parejas

---

## 📋 CONTENIDO DEL REPOSITORIO

| Archivo | Descripción |
|---------|-------------|
| `SEGUIMIENTO.md` | Este archivo - paso a paso de la práctica |
| `practica_enunciado.pdf` | PDF con el enunciado original de la práctica |
| `solucion_ejercicios.sql` | Script SQL con el esquema, datos y consultas de referencia |
| `scripts/` | Scripts generados durante la práctica |
| `json/` | Ficheros JSON generados desde PostgreSQL |
| `memoria/` | Memoria final de la práctica |

---

## 🎯 OBJETIVOS DE LA PRÁCTICA

1. Generar colecciones JSON desde PostgreSQL para todas las tablas base
2. Usar MongoDB Aggregation Framework para construir colecciones complejas
3. Diseñar algoritmo para agregar 100+ empleados más
4. Realizar consultas NoSQL equivalentes a las SQL del fichero de ejercicios
5. Analizar diferencias de rendimiento SQL vs NoSQL

---

## 📊 ESQUEMA RELACIONAL

### Tablas base:
- **DEPARTAMENTO** (Numero_D, Nombre_D, NSS_Gerente)
- **EMPLEADO** (NSS, Nombre, Apellidos, NSS_Supervisor, Fecha_Nac, Direccion, Ciudad, Sexo, Num_Dep, Salario)
- **PROYECTO** (Cod_P, Nombre_P, Lugar_P, Num_Dep)
- **TRABAJA_EN** (NSS_E, Cod_Proy, Horas)
- **FAMILIAR** (NSSE, Nombre, Sexo, Parentesco) → *No se usa en esta práctica*

---

## 🚀 PASO A PASO

### FASE 1: Preparación del entorno

#### 1.1 Acceder a PostgreSQL (MyApps - Escritorio Geología)

```bash
# Abrir terminal en el Escritorio Geología de MyApps
# PostgreSQL ya está instalado y configurado

# Conectarse a PostgreSQL
psql -U tu_usuario -d tu_base_de_datos

# O si hay un servicio específico de la asignatura:
# (consultar con el profesor el nombre exacto de la BD)
```

#### 1.2 Crear la base de datos y cargar el esquema

```sql
-- Crear base de datos (si no existe)
CREATE DATABASE practica_bbdd;
\c practica_bbdd;

-- Ejecutar el script SQL con el esquema y datos
\i solucion_ejercicios.sql
```

> **Nota:** El script `solucion_ejercicios.sql` contiene:
> - Creación de tablas (DEPARTAMENTO, EMPLEADO, PROYECTO, FAMILIAR, TRABAJA_EN)
> - Inserción de datos de ejemplo
> - 24 consultas SQL de referencia

#### 1.3 Verificar que los datos están cargados

```sql
-- Comprobar tablas
\dt

-- Verificar datos
SELECT * FROM empleado;
SELECT * FROM departamento;
SELECT * FROM proyecto;
SELECT * FROM trabaja_en;
```

---

### FASE 2: Generar JSON desde PostgreSQL (Punto 1)

#### 2.1 Exportar tabla EMPLEADO a JSON

```sql
-- Opción A: Usar row_to_json (una fila por línea)
COPY (
    SELECT row_to_json(empleado) 
    FROM empleado
) TO '/tmp/empleados.json';

-- Opción B: Usar json_agg (array JSON completo)
COPY (
    SELECT json_agg(row_to_json(empleado)) 
    FROM empleado
) TO '/tmp/empleados_array.json';
```

#### 2.2 Exportar tabla DEPARTAMENTO a JSON

```sql
COPY (
    SELECT json_agg(row_to_json(departamento)) 
    FROM departamento
) TO '/tmp/departamentos.json';
```

#### 2.3 Exportar tabla PROYECTO a JSON

```sql
COPY (
    SELECT json_agg(row_to_json(proyecto)) 
    FROM proyecto
) TO '/tmp/proyectos.json';
```

#### 2.4 Exportar tabla TRABAJA_EN a JSON

```sql
COPY (
    SELECT json_agg(row_to_json(trabaja_en)) 
    FROM trabaja_en
) TO '/tmp/trabaja_en.json';
```

#### 2.5 Alternativa: Generar JSON con estructura anidada desde PostgreSQL

```sql
-- Empleados con datos de departamento (join en PostgreSQL)
COPY (
    SELECT json_agg(
        json_build_object(
            'nss', e.nss,
            'nombre', e.nombre,
            'apellidos', e.apellidos,
            'salario', e.salario,
            'departamento', json_build_object(
                'numero_d', d.numero_d,
                'nombre_d', d.nombre_d
            )
        )
    )
    FROM empleado e
    JOIN departamento d ON e.num_dep = d.numero_d
) TO '/tmp/empleados_con_depto.json';
```

> **Nota:** Si PostgreSQL no permite escribir en `/tmp`, usar una ruta accesible o exportar desde psql con \o

---

### FASE 3: MongoDB - Importar JSON y Aggregation Framework (Punto 2)

#### 3.1 Instalar/Abrir MongoDB

```bash
# Verificar si MongoDB está instalado
mongod --version

# Si no está instalado, instalarlo (depende del sistema)
# En Ubuntu/Debian:
sudo apt-get install mongodb

# Iniciar servicio MongoDB
sudo service mongodb start

# Abrir shell de MongoDB
mongo
```

#### 3.2 Crear base de datos e importar colecciones

```bash
# Desde terminal (no desde mongo shell)
# Importar cada JSON generado

mongoimport --db practica_bbdd --collection empleados --file /tmp/empleados.json --jsonArray
mongoimport --db practica_bbdd --collection departamentos --file /tmp/departamentos.json --jsonArray
mongoimport --db practica_bbdd --collection proyectos --file /tmp/proyectos.json --jsonArray
mongoimport --db practica_bbdd --collection trabaja_en --file /tmp/trabaja_en.json --jsonArray
```

#### 3.3 Verificar importación

```javascript
// En mongo shell
use practica_bbdd

// Contar documentos
db.empleados.count()
db.departamentos.count()
db.proyectos.count()
db.trabaja_en.count()

// Ver primer documento
db.empleados.findOne()
```

---

### FASE 4: Aggregation Framework (Punto 2a, 2b, 2c)

#### 4a. Colección de Empleados con datos del Departamento

```javascript
db.empleados.aggregate([
    {
        $lookup: {
            from: "departamentos",
            localField: "num_dep",
            foreignField: "numero_d",
            as: "departamento"
        }
    },
    {
        $unwind: "$departamento"
    },
    {
        $project: {
            _id: 0,
            nss: 1,
            nombre: 1,
            apellidos: 1,
            salario: 1,
            departamento: {
                numero_d: "$departamento.numero_d",
                nombre_d: "$departamento.nombre_d"
            }
        }
    },
    {
        $out: "empleados_con_departamento"
    }
])

// Verificar resultado
db.empleados_con_departamento.find().pretty()
```

#### 4b. Colección de Departamentos con datos de sus Empleados

```javascript
db.departamentos.aggregate([
    {
        $lookup: {
            from: "empleados",
            localField: "numero_d",
            foreignField: "num_dep",
            as: "empleados"
        }
    },
    {
        $project: {
            _id: 0,
            numero_d: 1,
            nombre_d: 1,
            nss_gerente: 1,
            empleados: {
                $map: {
                    input: "$empleados",
                    as: "emp",
                    in: {
                        nss: "$$emp.nss",
                        nombre: "$$emp.nombre",
                        apellidos: "$$emp.apellidos",
                        salario: "$$emp.salario"
                    }
                }
            }
        }
    },
    {
        $out: "departamentos_con_empleados"
    }
])

// Verificar resultado
db.departamentos_con_empleados.find().pretty()
```

#### 4c. Empleados con Proyectos y Horas

```javascript
db.empleados.aggregate([
    {
        $lookup: {
            from: "trabaja_en",
            localField: "nss",
            foreignField: "nss_e",
            as: "trabajos"
        }
    },
    {
        $unwind: "$trabajos"
    },
    {
        $lookup: {
            from: "proyectos",
            localField: "trabajos.cod_proy",
            foreignField: "cod_p",
            as: "proyecto"
        }
    },
    {
        $unwind: "$proyecto"
    },
    {
        $group: {
            _id: "$nss",
            nombre: { $first: "$nombre" },
            apellidos: { $first: "$apellidos" },
            proyectos: {
                $push: {
                    cod_p: "$proyecto.cod_p",
                    nombre_p: "$proyecto.nombre_p",
                    horas: "$trabajos.horas"
                }
            }
        }
    },
    {
        $project: {
            _id: 0,
            nss: "$_id",
            nombre: 1,
            apellidos: 1,
            proyectos: 1
        }
    },
    {
        $out: "empleados_con_proyectos"
    }
])

// Verificar resultado
db.empleados_con_proyectos.find().pretty()
```

---

### FASE 5: Algoritmo para agregar 100+ empleados (Punto 3)

#### 5.1 Script Python para generar empleados aleatorios

```python
import json
import random
from datetime import datetime, timedelta

# Listas de datos para generar nombres aleatorios
nombres_h = ['CARLOS', 'PEDRO', 'MANUEL', 'JOSE', 'FRANCISCO', 'JAVIER', 
             'DAVID', 'DANIEL', 'MIGUEL', 'RAFAEL', 'ALBERTO', 'FERNANDO']
nombres_m = ['LAURA', 'MARTA', 'CRISTINA', 'PATRICIA', 'ELENA', 'SARA',
             'ANA', 'MARIA', 'LUCIA', 'PAULA', 'ALBA', 'CARMEN']
apellidos = ['GARCIA', 'LOPEZ', 'MARTINEZ', 'PEREZ', 'SANCHEZ', 'GONZALEZ',
             'RODRIGUEZ', 'FERNANDEZ', 'MORENO', 'JIMENEZ', 'RUIZ', 'HERNANDEZ']
ciudades = ['Madrid', 'Barcelona', 'Valencia', 'Sevilla', 'Bilbao', 'Zaragoza',
            'Malaga', 'Murcia', 'Palma', 'Las Palmas', 'Granada', 'Valladolid']

# Datos existentes (para mantener consistencia)
supervisores = ['28/123456', '28/342139', '28/999999', '28/000001', 
                '28/000010', '28/000020', '28/000030', '28/000040', '28/000050']
departamentos = [1, 2, 5]

nuevos_empleados = []

for i in range(100):
    sexo = random.choice(['H', 'M'])
    nombre = random.choice(nombres_h if sexo == 'H' else nombres_m)
    apellido1 = random.choice(apellidos)
    apellido2 = random.choice(apellidos)
    
    # Generar NSS único
    nss = f"29/{str(i+1).zfill(6)}"
    
    # Fecha nacimiento aleatoria (entre 1950 y 2000)
    dias = random.randint(0, 18250)
    fecha_nac = (datetime(1950, 1, 1) + timedelta(days=dias)).strftime('%Y-%m-%d')
    
    empleado = {
        "nss": nss,
        "nombre": nombre,
        "apellidos": f"{apellido1} {apellido2}",
        "nss_supervisor": random.choice(supervisores),
        "fecha_nac": fecha_nac,
        "direccion": f"Calle {random.randint(1, 200)}",
        "ciudad": random.choice(ciudades),
        "sexo": sexo,
        "num_dep": random.choice(departamentos),
        "salario": random.randint(700, 4000)
    }
    nuevos_empleados.append(empleado)

# Guardar a JSON
with open('/tmp/nuevos_empleados.json', 'w') as f:
    json.dump(nuevos_empleados, f, indent=2)

print(f"Generados {len(nuevos_empleados)} empleados nuevos")
```

#### 5.2 Importar a PostgreSQL

```sql
-- Crear tabla temporal para importar
CREATE TEMP TABLE temp_empleados (
    nss VARCHAR(10),
    nombre VARCHAR(25),
    apellidos VARCHAR(25),
    nss_supervisor VARCHAR(10),
    fecha_nac DATE,
    direccion VARCHAR(30),
    ciudad VARCHAR(15),
    sexo VARCHAR(1),
    num_dep INTEGER,
    salario INTEGER
);

-- Importar desde JSON (usando una herramienta externa o script)
-- Alternativa: usar psql con \copy o pgAdmin
```

#### 5.3 Importar a MongoDB

```bash
mongoimport --db practica_bbdd --collection empleados --file /tmp/nuevos_empleados.json --jsonArray
```

---

### FASE 6: Consultas NoSQL (Punto 4)

> **Nota:** Se deben realizar todas las consultas del fichero excepto 18, 19 y 22 (tabla FAMILIAR)

#### Consulta 1: Todas las combinaciones de empleados y departamentos

```javascript
// En SQL: SELECT * FROM EMPLEADO, DEPARTAMENTO;
// En MongoDB: $lookup con unwind (producto cartesiano)

db.empleados.aggregate([
    {
        $lookup: {
            from: "departamentos",
            pipeline: [],
            as: "dept"
        }
    },
    { $unwind: "$dept" }
])
```

#### Consulta 3: Salario de cada empleado

```javascript
// SQL: SELECT salario FROM EMPLEADO;
db.empleados.find({}, { salario: 1, _id: 0 })
```

#### Consulta 5: Empleados del departamento 5

```javascript
// SQL: SELECT * FROM EMPLEADO WHERE Num_Dep=5;
db.empleados.find({ num_dep: 5 })
```

#### Consulta 6: Empleados de 'Investigación' con info del departamento

```javascript
// SQL: SELECT e.*, d.* FROM EMPLEADO e, DEPARTAMENTO d 
//      WHERE d.Numero_D=e.Num_Dep AND d.nombre_D='Investigación';

db.empleados.aggregate([
    {
        $lookup: {
            from: "departamentos",
            localField: "num_dep",
            foreignField: "numero_d",
            as: "dept"
        }
    },
    { $unwind: "$dept" },
    { $match: { "dept.nombre_d": "Investigación" } }
])
```

#### Consulta 13: Total, máximo, mínimo y media de salarios

```javascript
// SQL: SELECT SUM(salario), MAX(salario), MIN(salario), AVG(salario) FROM EMPLEADO;

db.empleados.aggregate([
    {
        $group: {
            _id: null,
            total_salarios: { $sum: "$salario" },
            salario_max: { $max: "$salario" },
            salario_min: { $min: "$salario" },
            salario_avg: { $avg: "$salario" }
        }
    }
])
```

> **Ejercicio:** Completar el resto de consultas (1-24, excepto 18, 19, 22)

---

### FASE 7: Análisis SQL vs NoSQL (Punto 5)

#### Aspectos a comparar:

| Aspecto | SQL (PostgreSQL) | NoSQL (MongoDB) |
|---------|------------------|-----------------|
| **Esquema** | Rígido, tablas con tipos | Flexible, documentos JSON |
| **Joins** | INNER/LEFT JOIN nativo | $lookup (menos eficiente) |
| **Agregaciones** | GROUP BY, HAVING | Aggregation Pipeline |
| **Escalabilidad** | Vertical (scale-up) | Horizontal (sharding) |
| **Rendimiento** | Mejor para joins complejos | Mejor para lecturas simples |
| **Transacciones** | ACID completo | ACID desde v4.0 (limitado) |

#### Posibles variaciones significativas:

1. **Joins complejos:** PostgreSQL optimiza joins con índices; MongoDB $lookup es más lento
2. **Agregaciones grandes:** MongoDB puede ser más rápido con sharding
3. **Consultas ad-hoc:** PostgreSQL con SQL es más flexible

#### Soluciones propuestas:

- **Denormalización en MongoDB:** Pre-calcular joins frecuentes
- **Índices compuestos:** Crear índices en campos de búsqueda comunes
- **Sharding:** Distribuir colecciones grandes en múltiples servidores

---

## 📁 ESTRUCTURA DE ENTREGA

```
entrega/
├── memoria.pdf              # Memoria con explicaciones y capturas
├── json/
│   ├── empleados.json
│   ├── departamentos.json
│   ├── proyectos.json
│   └── trabaja_en.json
├── scripts/
│   ├── exportar_json.sql     # Scripts PostgreSQL
│   ├── aggregations.js       # Aggregation Framework
│   ├── generar_empleados.py  # Algoritmo punto 3
│   └── consultas_nosql.js    # Consultas MongoDB
└── README.md                 # Instrucciones de ejecución
```

---

## ⚠️ NOTAS IMPORTANTES

1. **Cualquier contenido de esta práctica puede ser objeto de pregunta en el examen**
2. **Entrega máxima:** 26 de mayo
3. **Formato:** Individual o parejas
4. **Subir a:** AV - sección Bloque 3 (se habilitará la entrega)
5. **FAMILIAR:** No se incluye en la práctica (consultas 18, 19, 22 omitidas)

---

## 🔗 RECURSOS ÚTILES

- [PostgreSQL JSON Functions](https://www.postgresql.org/docs/current/functions-json.html)
- [MongoDB Aggregation Pipeline](https://docs.mongodb.com/manual/aggregation/)
- [MongoDB $lookup](https://docs.mongodb.com/manual/reference/operator/aggregation/lookup/)

---

**Última actualización:** 2026-05-07
