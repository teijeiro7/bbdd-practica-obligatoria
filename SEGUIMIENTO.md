# PRÁCTICA OBLIGATORIA - Tecnologías de las Bases de Datos

> **Asignatura:** Tecnologías de las Bases de Datos
> **Bloque:** 3
> **Peso:** 10% de la nota final
> **Fecha límite:** 26 de mayo (día del examen de convocatoria ordinaria)
> **Entrega:** Subir a AV (se habilitará entrega en sección del Bloque 3) — memoria + ficheros JSON + código
> **Modalidad:** Individual o por parejas

---

## 📋 CONTENIDO DEL REPOSITORIO

| Archivo | Descripción |
|---------|-------------|
| `SEGUIMIENTO.md` | Este archivo — paso a paso de la práctica |
| `practica_enunciado.pdf` | PDF con el enunciado original de la práctica |
| `solucion_ejercicios.sql` | Script SQL con el esquema, datos y consultas de referencia (Oracle SQL) |
| `tablas_a_json.sql` | Script PostgreSQL para exportar tablas a JSON |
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
- **DEPARTAMENTO** (Numero_D NUMBER(2), Nombre_D VARCHAR2(25), NSS_Gerente VARCHAR2(10))
- **EMPLEADO** (NSS VARCHAR2(10), Nombre VARCHAR2(25), Apellidos VARCHAR2(25), NSS_Supervisor VARCHAR2(10), Fecha_Nac DATE, Direccion VARCHAR2(30), Ciudad VARCHAR2(15), Sexo VARCHAR2(1), Num_Dep NUMBER(2), Salario NUMBER(6))
- **PROYECTO** (Cod_P VARCHAR2(9), Nombre_P VARCHAR2(60), Lugar_P VARCHAR2(30), Num_Dep NUMBER(2))
- **TRABAJA_EN** (NSS_E VARCHAR2(10), Cod_Proy VARCHAR2(9), Horas NUMBER(4))
- **FAMILIAR** (NSSE VARCHAR2(10), Nombre VARCHAR2(30), Sexo VARCHAR2(1), Parentesco VARCHAR2(10)) → *No se usa en esta práctica (consultas 18, 19, 22 omitidas)*

### ⚠️ El script SQL original está en Oracle SQL (VARCHAR2, NUMBER, CASCADE CONSTRAINTS)
En MyApps el profesor usa Oracle, no PostgreSQL. Si intentas ejecutar el script en PostgreSQL dará error. **Alternativa para pruebas locales:** convertir tipos (VARCHAR2 → VARCHAR, NUMBER → INTEGER) y quitar CASCADE CONSTRAINTS.

---

## 🚀 PASO A PASO

---

### FASE 0: Entender MongoDB (leer teoría)

Antes de empezar, familiarízate con los conceptos clave de MongoDB:

**Documento** = unidad básica de datos (equivalente a una fila/tupla). Formato JSON.
**Colección** = conjunto de documentos (equivalente a una tabla).
**Schemaless** = no hace falta definir esquema antes de insertar (cada documento puede tener campos distintos).
**_id** = identificador único que MongoDB asigna automáticamente.

**Operadores básicos de consulta:**
| Operador | Significado |
|----------|-------------|
| `$eq` | igual que (=) |
| `$ne` | distinto de (<>) |
| `$gt` | mayor que (>) |
| `$gte` | mayor o igual (>=) |
| `$lt` | menor que (<) |
| `$lte` | menor o igual (<=) |
| `$in` | valor dentro de un array |
| `$nin` | valor NO dentro de un array |
| `$exists` | el campo existe (true/false) |
| `$regex` | expresión regular (LIKE) |
| `$all` | array contiene todos los valores |
| `$size` | array del tamaño exacto |
| `$elemMatch` | elemento del array cumple todas las condiciones |

**Operadores lógicos:** `$and`, `$or`, `$nor`, `$not`

---

### FASE 1: Preparación del entorno

#### 1.1 Acceder a la BD (MyApps — Escritorio Geología)

```bash
# Conectarse a Oracle (la BD que usa el profesor)
sqlplus usuario/contraseña@host:puerto/SID

# Si usas PostgreSQL local para pruebas:
psql -U postgres -d practica_bbdd
```

#### 1.2 Crear la base de datos y cargar el esquema (si usas PostgreSQL)

```sql
CREATE DATABASE practica_bbdd;
\c practica_bbdd;

-- Convertir el script Oracle a PostgreSQL:
-- VARCHAR2 -> VARCHAR
-- NUMBER -> INTEGER
-- CASCADE CONSTRAINTS -> CASCADE
-- to_date -> TO_DATE (Oracle y PostgreSQL aceptan similar)

-- Esquema adaptado a PostgreSQL:
DROP TABLE IF EXISTS TRABAJA_EN CASCADE;
DROP TABLE IF EXISTS FAMILIAR CASCADE;
DROP TABLE IF EXISTS EMPLEADO CASCADE;
DROP TABLE IF EXISTS PROYECTO CASCADE;
DROP TABLE IF EXISTS DEPARTAMENTO CASCADE;

CREATE TABLE DEPARTAMENTO (
    Numero_D INTEGER PRIMARY KEY,
    Nombre_D VARCHAR(25),
    NSS_Gerente VARCHAR(10)
);

CREATE TABLE PROYECTO (
    Cod_P VARCHAR(9) PRIMARY KEY,
    Nombre_P VARCHAR(60),
    Lugar_P VARCHAR(30),
    Num_Dep INTEGER REFERENCES DEPARTAMENTO(Numero_D)
);

CREATE TABLE EMPLEADO (
    NSS VARCHAR(10) PRIMARY KEY,
    Nombre VARCHAR(25),
    Apellidos VARCHAR(25),
    NSS_Supervisor VARCHAR(10) REFERENCES EMPLEADO(NSS),
    Fecha_Nac DATE,
    Direccion VARCHAR(30),
    Ciudad VARCHAR(15),
    Sexo VARCHAR(1),
    Num_Dep INTEGER REFERENCES DEPARTAMENTO(Numero_D),
    Salario INTEGER
);

ALTER TABLE DEPARTAMENTO ADD FOREIGN KEY (NSS_Gerente) REFERENCES EMPLEADO(NSS);

CREATE TABLE TRABAJA_EN (
    NSS_E VARCHAR(10) REFERENCES EMPLEADO(NSS),
    Cod_Proy VARCHAR(9) REFERENCES PROYECTO(Cod_P),
    Horas INTEGER,
    PRIMARY KEY (NSS_E, Cod_Proy)
);

-- Insertar datos (del solucion_ejercicios.sql adaptado)
```

#### 1.3 Verificar que los datos están cargados

```sql
\dt
SELECT * FROM empleado;
SELECT * FROM departamento;
SELECT * FROM proyecto;
SELECT * FROM trabaja_en;
```

---

### FASE 2: Generar JSON desde PostgreSQL / Oracle (Punto 1)

#### 2.1 Exportar cada tabla a JSON

**PostgreSQL:**
```sql
-- Exportar EMPLEADO
COPY (
    SELECT json_agg(row_to_json(e)) FROM (
        SELECT nss, nombre, apellidos, nss_supervisor,
               fecha_nac::text, direccion, ciudad, sexo, num_dep, salario
        FROM empleado
    ) e
) TO '/tmp/empleados.json';

-- Exportar DEPARTAMENTO
COPY (
    SELECT json_agg(row_to_json(d)) FROM departamento d
) TO '/tmp/departamentos.json';

-- Exportar PROYECTO
COPY (
    SELECT json_agg(row_to_json(p)) FROM proyecto p
) TO '/tmp/proyectos.json';

-- Exportar TRABAJA_EN
COPY (
    SELECT json_agg(row_to_json(t)) FROM trabaja_en t
) TO '/tmp/trabaja_en.json';
```

**⚠️ Atención:** `row_to_json` y `json_agg` son de PostgreSQL. Si usas Oracle, necesitarás funciones JSON alternativas (`JSON_OBJECT`, `JSON_ARRAYAGG`, `DBMS_JSON`).

#### 2.2 Copiar los JSON a una carpeta local

```bash
mkdir -p /ruta/local/json
cp /tmp/*.json /ruta/local/json/
```

---

### FASE 3: MongoDB — Importar colecciones (Punto 2)

#### 3.1 Abrir MongoDB

```bash
# Si es local:
mongosh

# Si usas MongoDB Atlas o Compass, conectar al cluster
```

#### 3.2 Crear BD e importar

```bash
# Desde terminal (fuera de mongosh)
mongoimport --db practica_bbdd --collection empleados --file /tmp/empleados.json --jsonArray
mongoimport --db practica_bbdd --collection departamentos --file /tmp/departamentos.json --jsonArray
mongoimport --db practica_bbdd --collection proyectos --file /tmp/proyectos.json --jsonArray
mongoimport --db practica_bbdd --collection trabaja_en --file /tmp/trabaja_en.json --jsonArray
```

#### 3.3 Verificar importación

```javascript
use practica_bbdd

// Ver colecciones
show collections

// Contar documentos
db.empleados.countDocuments()
db.departamentos.countDocuments()
db.proyectos.countDocuments()
db.trabaja_en.countDocuments()

// Ver muestra de datos
db.empleados.findOne()
```

---

### FASE 4: Aggregation Framework (Punto 2a, 2b, 2c)

El **Aggregation Pipeline** es una tubería de etapas (stages). Cada etapa transforma los documentos y pasa el resultado a la siguiente.

**Etapas principales del pipeline:**

| Stage | Función | Como SQL |
|-------|---------|----------|
| `$project` | Proyección / reestructurar campos | SELECT |
| `$match` | Filtrar documentos | WHERE |
| `$group` | Agrupar con acumuladores | GROUP BY |
| `$sort` | Ordenar | ORDER BY |
| `$limit` | Limitar docs | LIMIT |
| `$skip` | Saltar docs | OFFSET |
| `$unwind` | Descomponer arrays en varios docs | — |
| `$lookup` | Left outer join entre colecciones | JOIN |
| `$out` | Escribir resultado a colección | CREATE TABLE AS |
| `$sample` | Docs aleatorios | — |

**Acumuladores para `$group`:**
`$sum`, `$avg`, `$max`, `$min`, `$first`, `$last`, `$push` (crea array), `$addToSet` (array sin duplicados)

---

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

// Verificar
db.empleados_con_departamento.find().pretty()
```

---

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

// Verificar
db.departamentos_con_empleados.find().pretty()
```

---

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

// Verificar
db.empleados_con_proyectos.find().pretty()
```

---

### FASE 5: Algoritmo para agregar 100+ empleados (Punto 3)

#### 5.1 Script Python para generar empleados aleatorios

```python
import json, random
from datetime import datetime, timedelta

nombres_h = ['CARLOS', 'PEDRO', 'MANUEL', 'JOSE', 'FRANCISCO', 'JAVIER',
             'DAVID', 'DANIEL', 'MIGUEL', 'RAFAEL', 'ALBERTO', 'FERNANDO']
nombres_m = ['LAURA', 'MARTA', 'CRISTINA', 'PATRICIA', 'ELENA', 'SARA',
             'ANA', 'MARIA', 'LUCIA', 'PAULA', 'ALBA', 'CARMEN']
apellidos = ['GARCIA', 'LOPEZ', 'MARTINEZ', 'PEREZ', 'SANCHEZ', 'GONZALEZ',
             'RODRIGUEZ', 'FERNANDEZ', 'MORENO', 'JIMENEZ', 'RUIZ', 'HERNANDEZ']
ciudades = ['Madrid', 'Barcelona', 'Valencia', 'Sevilla', 'Bilbao', 'Zaragoza',
            'Malaga', 'Murcia', 'Palma', 'Las Palmas', 'Granada', 'Valladolid']

supervisores = ['28/123456', '28/342139', '28/999999', '28/000001',
                '28/000010', '28/000020', '28/000030', '28/000040', '28/000050']
departamentos = [1, 2, 5]

nuevos_empleados = []
for i in range(100):
    sexo = random.choice(['H', 'M'])
    nombre = random.choice(nombres_h if sexo == 'H' else nombres_m)
    apellido1, apellido2 = random.choice(apellidos), random.choice(apellidos)
    nss = f"29/{str(i+1).zfill(6)}"
    dias = random.randint(0, 18250)
    fecha_nac = (datetime(1950, 1, 1) + timedelta(days=dias)).strftime('%Y-%m-%d')

    empleado = {
        "nss": nss, "nombre": nombre,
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

with open('/tmp/nuevos_empleados.json', 'w') as f:
    json.dump(nuevos_empleados, f, indent=2)

print(f"Generados {len(nuevos_empleados)} empleados nuevos")
```

#### 5.2 Exportar también TRABAJA_EN y PROYECTO adicionales (opcional pero recomendable para que las consultas tengan sentido con 100+ empleados)

```python
# Generar relaciones trabaja_en aleatorias para los nuevos empleados
cod_proyectos = ['123456789', '123000000', '999999999', '777777777']
nuevos_trabajos = []

for emp in nuevos_empleados:
    num_proyectos = random.randint(1, 3)
    proyectos_asignados = random.sample(cod_proyectos, num_proyectos)
    for cp in proyectos_asignados:
        nuevos_trabajos.append({
            "nss_e": emp["nss"],
            "cod_proy": cp,
            "horas": random.randint(20, 400)
        })

with open('/tmp/nuevos_trabajos.json', 'w') as f:
    json.dump(nuevos_trabajos, f, indent=2)

print(f"Generadas {len(nuevos_trabajos)} relaciones trabaja_en nuevas")
```

#### 5.3 Importar a MongoDB

```bash
mongoimport --db practica_bbdd --collection empleados --file /tmp/nuevos_empleados.json --jsonArray
mongoimport --db practica_bbdd --collection trabaja_en --file /tmp/nuevos_trabajos.json --jsonArray

# Verificar
mongosh --eval "use practica_bbdd; db.empleados.countDocuments()"
```

---

### FASE 6: Consultas NoSQL (Punto 4)

> Realizar TODAS las consultas del fichero `solucion_ejercicios.sql` excepto 18, 19 y 22 (tabla FAMILIAR).

Guardar en `scripts/consultas_nosql.js`

---

#### Consulta 1 — Todas las combinaciones de empleados y departamentos

```sql
SELECT * FROM EMPLEADO, DEPARTAMENTO;
```

```javascript
// Producto cartesiano: $lookup sin condiciones (pipeline vacío)
db.empleados.aggregate([
    {
        $lookup: {
            from: "departamentos",
            pipeline: [],
            as: "departamentos"
        }
    },
    { $unwind: "$departamentos" },
    { $project: { _id: 0, "departamentos._id": 0 } } // opcional
])
```

---

#### Consulta 2 — NSS de empleados y nombres de departamento

```sql
SELECT e.NSS, d.nombre_D FROM EMPLEADO e, DEPARTAMENTO d;
```

```javascript
db.empleados.aggregate([
    {
        $lookup: {
            from: "departamentos",
            pipeline: [],
            as: "departamentos"
        }
    },
    { $unwind: "$departamentos" },
    {
        $project: {
            _id: 0,
            nss: 1,
            nombre_d: "$departamentos.nombre_d"
        }
    }
])
```

---

#### Consulta 3 — Salario de cada empleado

```sql
SELECT salario FROM EMPLEADO;
```

```javascript
db.empleados.find({}, { salario: 1, _id: 0 })
```

---

#### Consulta 4 — Salarios distintos

```sql
SELECT DISTINCT salario FROM EMPLEADO;
```

```javascript
db.empleados.aggregate([
    { $group: { _id: "$salario" } },
    { $project: { _id: 0, salario: "$_id" } }
])
```

---

#### Consulta 5 — Empleados del departamento 5

```sql
SELECT * FROM EMPLEADO WHERE Num_Dep = 5;
```

```javascript
db.empleados.find({ num_dep: 5 })
```

---

#### Consulta 6 — Empleados de 'Investigación' con info del departamento

```sql
SELECT e.*, d.* FROM EMPLEADO e, DEPARTAMENTO d
WHERE d.Numero_D = e.Num_Dep AND d.nombre_D = 'Investigación';
```

```javascript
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

---

#### Consulta 7 — Empleados de Móstoles

```sql
SELECT Nombre, Apellidos FROM EMPLEADO WHERE Ciudad = 'Móstoles';
```

**Dato real:** En los datos, la ciudad es 'M stoles' (sin acento, con espacio).

```javascript
db.empleados.find(
    { ciudad: { $regex: /M.stoles/ } },
    { _id: 0, nombre: 1, apellidos: 1 }
)
```

---

#### Consulta 8 — Ciudad que empiece por 'M' y termine por 'les'

```sql
SELECT Nombre, Apellidos FROM EMPLEADO WHERE Ciudad LIKE 'M%les';
```

```javascript
db.empleados.find(
    { ciudad: { $regex: /^M.*les$/ } },
    { _id: 0, nombre: 1, apellidos: 1 }
)
```

---

#### Consulta 9 — Departamento, nombre y apellidos ordenados

```sql
SELECT D.Nombre_D, E.Nombre, E.Apellidos
FROM DEPARTAMENTO D, EMPLEADO E
WHERE D.Numero_D = E.Num_Dep
ORDER BY D.Nombre_D DESC, E.Apellidos ASC;
```

```javascript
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
    {
        $project: {
            _id: 0,
            nombre_d: "$dept.nombre_d",
            nombre: 1,
            apellidos: 1
        }
    },
    { $sort: { nombre_d: -1, apellidos: 1 } }
])
```

---

#### Consulta 10 — NSS de empleados del departamento 1, 2 o 3

```sql
SELECT NSS FROM EMPLEADO WHERE Num_Dep IN (1, 2, 3);
```

```javascript
db.empleados.find(
    { num_dep: { $in: [1, 2, 3] } },
    { _id: 0, nss: 1 }
)
```

---

#### Consulta 11 — Empleados con salario desconocido (nulo)

```sql
SELECT Nombre, Apellidos FROM EMPLEADO WHERE Salario IS NULL;
```

```javascript
// En MongoDB: $exists: true + $eq: null para distinguir null de "no existe"
db.empleados.find(
    { salario: null },
    { _id: 0, nombre: 1, apellidos: 1 }
)

// Para excluir documentos que NO tengan el campo salario:
db.empleados.find(
    { $and: [ { salario: null }, { salario: { $exists: true } } ] },
    { _id: 0, nombre: 1, apellidos: 1 }
)
```

---

#### Consulta 12 — Empleados con datos de su supervisor

```sql
SELECT e.Nombre, e.Apellidos, sup.Nombre, sup.Apellidos
FROM EMPLEADO e, EMPLEADO sup
WHERE e.NSS_Supervisor = sup.NSS;
```

```javascript
// Self-join con $lookup a la misma colección
db.empleados.aggregate([
    {
        $lookup: {
            from: "empleados",
            localField: "nss_supervisor",
            foreignField: "nss",
            as: "supervisor"
        }
    },
    { $unwind: { path: "$supervisor", preserveNullAndEmptyArrays: true } },
    {
        $project: {
            _id: 0,
            nombre_emp: "$nombre",
            apellidos_emp: "$apellidos",
            nombre_sup: "$supervisor.nombre",
            apellidos_sup: "$supervisor.apellidos"
        }
    }
])
```

---

#### Consulta 13 — Total, máximo, mínimo y media de salarios

```sql
SELECT SUM(salario) TOTAL, MAX(salario), MIN(salario), AVG(salario)
FROM EMPLEADO;
```

```javascript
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

---

#### Consulta 14 — Total, máximo, mínimo y media de Investigación

```sql
SELECT SUM(Salario), MAX(Salario), MIN(Salario), AVG(Salario)
FROM EMPLEADO e, DEPARTAMENTO d
WHERE e.Num_Dep = d.Numero_D AND d.Nombre_D = 'Investigación';
```

```javascript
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
    { $match: { "dept.nombre_d": "Investigación" } },
    {
        $group: {
            _id: null,
            total: { $sum: "$salario" },
            maximo: { $max: "$salario" },
            minimo: { $min: "$salario" },
            media: { $avg: "$salario" }
        }
    }
])
```

---

#### Consulta 15 — Número de empleados de Investigación

```sql
SELECT COUNT(e.NSS)
FROM EMPLEADO e, DEPARTAMENTO d
WHERE e.Num_Dep = d.Numero_D AND d.Nombre_D = 'Investigación';
```

```javascript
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
    { $match: { "dept.nombre_d": "Investigación" } },
    { $count: "num_empleados" }
])

// Alternativa más simple si ya conoces el numero_d:
db.empleados.countDocuments({ num_dep: 5 })
```

---

#### Consulta 16 — Número de salarios diferentes

```sql
SELECT COUNT(DISTINCT Salario) FROM EMPLEADO;
```

```javascript
db.empleados.aggregate([
    { $group: { _id: "$salario" } },
    { $count: "salarios_distintos" }
])
```

---

#### Consulta 17 — Empleados en mismo proyecto y horas que '28/342139'

```sql
SELECT DISTINCT NSS_E FROM TRABAJA_EN
WHERE (Cod_Proy, Horas) IN
    (SELECT Cod_Proy, Horas FROM TRABAJA_EN WHERE NSS_E = '28/342139')
AND NSS_E <> '28/342139';
```

```javascript
db.trabaja_en.aggregate([
    {
        $lookup: {
            from: "trabaja_en",
            let: { cp: "$cod_proy", hrs: "$horas" },
            pipeline: [
                {
                    $match: {
                        $expr: {
                            $and: [
                                { $eq: ["$cod_proy", "$$cp"] },
                                { $eq: ["$horas", "$$hrs"] },
                                { $eq: ["$nss_e", "28/342139"] }
                            ]
                        }
                    }
                }
            ],
            as: "coinciden"
        }
    },
    { $match: { "coinciden.0": { $exists: true }, nss_e: { $ne: "28/342139" } } },
    { $group: { _id: "$nss_e" } },
    { $project: { _id: 0, nss_e: "$_id" } }
])
```

---

#### Consulta 20 — Departamentos con >5 empleados que ganan >3000

```sql
SELECT d.Nombre_D, COUNT(*)
FROM DEPARTAMENTO d, EMPLEADO e
WHERE d.Numero_D = e.Num_Dep
  AND e.Salario > 3000
  AND d.Numero_D IN (
      SELECT Num_Dep FROM EMPLEADO GROUP BY Num_Dep HAVING COUNT(*) > 5
  )
GROUP BY d.Nombre_D;
```

```javascript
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
    // Primero: identificar departamentos con >5 empleados
    {
        $group: {
            _id: "$dept.nombre_d",
            num_empleados_total: { $sum: 1 },
            empleados_mas_3000: {
                $sum: { $cond: [{ $gt: ["$salario", 3000] }, 1, 0] }
            }
        }
    },
    // Filtrar solo los que tienen >5 empleados
    { $match: { num_empleados_total: { $gt: 5 } } },
    {
        $project: {
            _id: 0,
            nombre_d: "$_id",
            empleados_mas_3000: 1
        }
    }
])
```

---

#### Consulta 21 — Salario mayor que cualquiera del departamento 5

```sql
SELECT Nombre, Apellidos FROM EMPLEADO
WHERE Salario > ALL (SELECT Salario FROM EMPLEADO WHERE Num_Dep = 5);
-- Equivalente: Salario > (SELECT MAX(Salario) FROM EMPLEADO WHERE Num_Dep = 5)
```

```javascript
// Versión con subconsulta (dos agregaciones)
const maxSalarioDep5 = db.empleados.aggregate([
    { $match: { num_dep: 5 } },
    { $group: { _id: null, max_sal: { $max: "$salario" } } }
]).toArray()[0].max_sal;

db.empleados.find(
    { salario: { $gt: maxSalarioDep5 } },
    { _id: 0, nombre: 1, apellidos: 1 }
)

// Versión en un solo pipeline:
db.empleados.aggregate([
    {
        $lookup: {
            from: "empleados",
            pipeline: [
                { $match: { num_dep: 5 } },
                { $group: { _id: null, max_sal: { $max: "$salario" } } }
            ],
            as: "max_dep5"
        }
    },
    { $unwind: "$max_dep5" },
    { $match: { $expr: { $gt: ["$salario", "$max_dep5.max_sal"] } } },
    { $project: { _id: 0, nombre: 1, apellidos: 1 } }
])
```

---

#### Consulta 23 — Empleados que trabajan en TODOS los proyectos del departamento 5

```sql
SELECT Nombre FROM EMPLEADO
WHERE NSS NOT IN (
    SELECT NSS FROM (
        SELECT * FROM
            (SELECT NSS FROM EMPLEADO),
            (SELECT COD_P FROM PROYECTO WHERE NUM_DEP = 5)
        MINUS
        SELECT NSS_E, COD_PROY FROM TRABAJA_EN
    )
);
```

```javascript
// Lógica: empleados cuyo conjunto de proyectos cubre TODOS los del dept 5
// 1. Obtener todos los proyectos del departamento 5
const proyectosDep5 = db.proyectos.distinct("cod_p", { num_dep: 5 });

// 2. Empleados que han trabajado en TODOS esos proyectos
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
        $project: {
            _id: 0,
            nombre: 1,
            proyectos_trabajados: {
                $reduce: {
                    input: "$trabajos",
                    initialValue: [],
                    in: { $concatArrays: ["$$value", ["$$this.cod_proy"]] }
                }
            }
        }
    },
    // Solo los que tienen al menos tantos proyectos distintos como los del dept 5
    {
        $match: {
            $expr: {
                $eq: [
                    { $size: { $setIntersection: ["$proyectos_trabajados", proyectosDep5] } },
                    { $size: proyectosDep5 }
                ]
            }
        }
    }
])
```

---

#### Consulta 24 — Proyectos donde participa un empleado apellidado 'Silvano'

```sql
(SELECT p.Cod_P FROM PROYECTO p, DEPARTAMENTO d, EMPLEADO e
 WHERE p.Num_Dep = d.Numero_D
   AND d.NSS_Gerente = e.NSS
   AND e.Apellidos = 'Silvano')
UNION
(SELECT t.Cod_Proy FROM TRABAJA_EN t, EMPLEADO e
 WHERE e.NSS = t.NSS_E
   AND e.Apellidos = 'Silvano');
```

```javascript
// Opción 1: Como gerente (proyectos del departamento que gerencia)
const proyectos_gerente = db.empleados.aggregate([
    { $match: { apellidos: "Silvano" } },
    {
        $lookup: {
            from: "departamentos",
            localField: "nss",
            foreignField: "nss_gerente",
            as: "dept_gerencia"
        }
    },
    { $unwind: "$dept_gerencia" },
    {
        $lookup: {
            from: "proyectos",
            localField: "dept_gerencia.numero_d",
            foreignField: "num_dep",
            as: "proyectos"
        }
    },
    { $unwind: "$proyectos" },
    { $group: { _id: "$proyectos.cod_p" } },
    { $project: { _id: 0, cod_p: "$_id" } }
]).toArray().map(d => d.cod_p);

// Opción 2: Como trabajador
const proyectos_trabajador = db.empleados.aggregate([
    { $match: { apellidos: "Silvano" } },
    {
        $lookup: {
            from: "trabaja_en",
            localField: "nss",
            foreignField: "nss_e",
            as: "trabajos"
        }
    },
    { $unwind: "$trabajos" },
    { $group: { _id: "$trabajos.cod_proy" } },
    { $project: { _id: 0, cod_p: "$_id" } }
]).toArray().map(d => d.cod_p);

// Unión (sin duplicados)
const union = [...new Set([...proyectos_gerente, ...proyectos_trabajador])];
printjson(union);
```

---

### FASE 7: Índices para optimización

Los índices en MongoDB se implementan como árboles-B. Aceleran las búsquedas pero ralentizan las escrituras.

#### Tipos de índices

```javascript
// Índice simple (1 campo)
db.empleados.createIndex({ num_dep: 1 })

// Índice compuesto (varios campos)
// Útil para consultas que filtran por num_dep Y salario
db.empleados.createIndex({ num_dep: 1, salario: -1 })

// Índice único (no permite duplicados)
db.empleados.createIndex({ nss: 1 }, { unique: true })

// Índice disperso (sparse) — solo documentos que TIENEN el campo
db.empleados.createIndex({ salario: 1 }, { sparse: true })

// Índice parcial — solo documentos que cumplen condición
db.empleados.createIndex(
    { salario: 1 },
    { partialFilterExpression: { salario: { $gt: 2000 } } }
)

// Índice textual — para búsquedas de texto completo
db.empleados.createIndex({ apellidos: "text", nombre: "text" })
db.empleados.find({ $text: { $search: "Silvano" } })
```

#### Índices recomendados para esta práctica

```javascript
// Para consultas con joins ($lookup)
db.empleados.createIndex({ nss: 1 }, { unique: true })
db.empleados.createIndex({ num_dep: 1 })
db.empleados.createIndex({ nss_supervisor: 1 })
db.departamentos.createIndex({ numero_d: 1 }, { unique: true })
db.departamentos.createIndex({ nombre_d: 1 })
db.proyectos.createIndex({ cod_p: 1 }, { unique: true })
db.proyectos.createIndex({ num_dep: 1 })
db.trabaja_en.createIndex({ nss_e: 1 })
db.trabaja_en.createIndex({ cod_proy: 1 })

// Índice compuesto útil para consulta 17
db.trabaja_en.createIndex({ nss_e: 1, cod_proy: 1, horas: 1 })
```

#### Ver índices creados

```javascript
db.empleados.getIndexes()
db.trabaja_en.getIndexes()
```

#### Analizar plan de ejecución (explicar rendimiento)

```javascript
// En mongosh:
db.empleados.find({ num_dep: 5 }).explain("executionStats")

// En Compass: botón "Explain Plan" sobre la consulta
```

---

### FASE 8: Análisis SQL vs NoSQL (Punto 5)

#### Tabla comparativa

| Aspecto | SQL (Oracle/PostgreSQL) | NoSQL (MongoDB) |
|---------|------------------|-----------------|
| **Esquema** | Rígido, tablas con tipos definidos | Flexible, documentos JSON (schemaless) |
| **Joins** | JOIN nativo (optimizado con índices) | `$lookup` (menos eficiente que JOIN SQL) |
| **Agregaciones** | GROUP BY, HAVING con funciones agregadas | Aggregation Pipeline (más verboso pero flexible) |
| **Escalabilidad** | Vertical (escalar hardware del servidor) | Horizontal (sharding — añadir más servidores) |
| **Rendimiento joins** | SQL optimiza joins con índices y estadísticas | `$lookup` recorre colecciones completas si no hay índices |
| **Transacciones** | ACID completo desde siempre | ACID desde v4.0 (limitado a 60s de ejecución) |
| **Modelado** | Normalizado (evitar redundancia) | Desnormalizado (datos juntos si se consultan juntos) |

#### Posibles variaciones significativas

1. **Joins múltiples** (consulta 12 con self-join, consulta 24 con UNION):
   - SQL lo resuelve con un plan optimizado y índices
   - MongoDB necesita `$lookup` + `$unwind` + `$group`, más etapas en el pipeline

2. **Subconsultas** (consulta 17, 21, 23):
   - SQL tiene subconsultas anidadas con semántica clara
   - MongoDB requiere pipelines anidados o `$lookup` con `pipeline` interno

3. **Consultas con ALL/SOME** (consulta 21):
   - SQL: `Salario > ALL (SELECT ...)` es directo
   - MongoDB: necesita calcular el máximo primero (con `$group`) y luego comparar

4. **División de conjuntos / MINUS** (consulta 23):
   - SQL: operaciones de conjuntos nativas (MINUS, INTERSECT)
   - MongoDB: `$setIntersection`, `$setDifference`, más complejo

#### Soluciones propuestas

| Problema | Solución |
|----------|----------|
| `$lookup` lento | Crear índices en los campos usados en `localField` / `foreignField` |
| Muchos `$unwind` | Desnormalizar datos: si siempre necesitas empleado+depto, guardarlos juntos |
| Consultas repetitivas | Pre-calcular colecciones con `$out` (ej: `empleados_con_departamento`) |
| Fallos de memoria en pipelines | Usar `allowDiskUse: true` en agregaciones pesadas |
| Búsquedas lentas textuales | Crear índices `text` en campos de búsqueda frecuente |

---

### FASE 9: Guardar todo y entregar

#### Estructura de entrega

```
entrega/
├── memoria.pdf                 # Memoria con explicaciones y capturas
├── json/
│   ├── empleados.json
│   ├── departamentos.json
│   ├── proyectos.json
│   └── trabaja_en.json
├── scripts/
│   ├── exportar_json.sql       # Scripts PostgreSQL / Oracle
│   ├── aggregations.js         # FASE 4: Aggregation Framework
│   ├── generar_empleados.py    # FASE 5: Algoritmo punto 3
│   ├── consultas_nosql.js      # FASE 6: Consultas MongoDB
│   └── crear_indices.js        # FASE 7: Índices
└── README.md                   # Instrucciones de ejecución
```

#### Guardar los scripts y hacer commit

```bash
mkdir -p scripts json
cp /tmp/*.json json/
# Copiar los scripts MongoDB generados a scripts/

git add -A
git commit -m "Actualización SEGUIMIENTO: MongoDB y consultas completas"
git push
```

---

### 🧠 Referencia rápida: Operadores MongoDB

**Query operators:**
```
$eq, $ne, $gt, $gte, $lt, $lte     → comparación
$in, $nin                           → pertenencia
$and, $or, $nor, $not               → lógicos
$exists, $type                      → existencia/tipo
$all, $size, $elemMatch             → arrays
$regex                              → expresiones regulares
```

**Update operators:**
```
$set, $unset            → fijar/eliminar campos
$inc, $mul              → incrementar/multiplicar
$rename, $min, $max     → renombrar, mínimo/máximo
$push, $pop, $pull      → modificar arrays
$addToSet               → añadir a array si no existe
```

**Aggregation pipeline stages:**
```
$project  → proyección y transformación
$match    → filtrar documentos
$group    → agrupar con acumuladores
$sort     → ordenar
$limit    → limitar docs
$skip     → saltar docs
$unwind   → descomponer arrays
$lookup   → left outer join
$out      → escribir resultado a colección
$sample   → docs aleatorios
$count    → contar docs
```

**Expresiones de grupo (acumuladores):**
```
$sum, $avg, $max, $min    → estadísticos
$first, $last             → primero/último
$push, $addToSet          → crear arrays
```

---

## ⚠️ NOTAS IMPORTANTES

1. **Cualquier contenido de esta práctica puede ser objeto de pregunta en el examen**
2. **Entrega máxima:** 26 de mayo
3. **Formato:** Individual o parejas
4. **Subir a:** AV — sección Bloque 3 (se habilitará la entrega)
5. **FAMILIAR:** No se incluye en la práctica (consultas 18, 19, 22 omitidas)
6. **Los PDFs de teoría de MongoDB están en la carpeta de recursos de la asignatura**

---

## 🔗 RECURSOS ÚTILES

- [PostgreSQL JSON Functions](https://www.postgresql.org/docs/current/functions-json.html)
- [MongoDB Aggregation Pipeline](https://docs.mongodb.com/manual/aggregation/)
- [MongoDB $lookup](https://docs.mongodb.com/manual/reference/operator/aggregation/lookup/)
- [MongoDB Query Operators](https://docs.mongodb.com/manual/reference/operator/query/)
- [MongoDB Update Operators](https://docs.mongodb.com/manual/reference/operator/update/)
- [MongoDB Indexes](https://docs.mongodb.com/manual/indexes/)

---

**Última actualización:** 2026-05-08 10:30 CET
