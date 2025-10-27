# 🧠 Semana 11: Respaldo y Restauración en PostgreSQL

**Administración de Bases de Datos**  
**Unidad 4: Gestión de Seguridad y Continuidad**

---

## 🎯 Objetivos de la Clase

Al finalizar esta sesión, serás capaz de:

✅ Crear respaldos lógicos usando `pg_dump`  
✅ Restaurar bases de datos con `pg_restore`  
✅ Implementar respaldos físicos con `pg_basebackup`  
✅ Simular recuperación ante pérdida de datos  
✅ Automatizar respaldos con `crontab`  

---

## 🧩 Conceptos Clave

### Tipos de Respaldo en PostgreSQL

| Tipo | Herramienta | Qué respalda | Cuándo usar |
|------|-------------|--------------|-------------|
| **Lógico** | `pg_dump` | Objetos individuales (tablas, esquemas, BD) | Migración, respaldo selectivo |
| **Físico** | `pg_basebackup` | Cluster completo | Recuperación total, réplica |
| **Continuo** | WAL archiving | Transacciones en tiempo real | PITR (Point-in-Time Recovery) |

### Formatos de pg_dump

| Opción | Formato | Extensión | Características |
|--------|---------|-----------|-----------------|
| `-Fp` | Plain SQL | `.sql` | Texto plano, fácil de editar |
| `-Fc` | Custom | `.dump` | **Comprimido, restauración selectiva** ⭐ |
| `-Ft` | Tar | `.tar` | Compatible con tar |
| `-Fd` | Directory | carpeta | Paralelizable, para BD grandes |

---

## 📝 Actividades de Clase

### 🔹 Actividad 1: Preparación del Entorno (15 min)

**1.1 Verificar PostgreSQL**

```bash
# Verificar versión
psql --version

# Conectar como usuario postgres
sudo -i -u postgres
psql
```

**1.2 Crear Base de Datos de Prueba**

```sql
-- Ejecutar el script de dataset
\i /ruta/dataset_dvdventas.sql

-- Verificar creación
\c bd_lab
\dt

-- Ver datos
SELECT * FROM clientes LIMIT 5;
SELECT COUNT(*) FROM ventas;
```

**✅ Checkpoint:** ¿Tienes la base de datos `bd_lab` con 5 tablas creadas?

---

### 🔹 Actividad 2: Respaldo Lógico con pg_dump (30 min)

**2.1 Respaldo de una Tabla**

```bash
# Salir de psql
\q

# Crear directorio para backups
mkdir -p /backups
cd /backups

# Respaldar solo tabla clientes
pg_dump -U postgres -d bd_lab -t clientes -Fc -f clientes_backup.dump

# Verificar archivo creado
ls -lh clientes_backup.dump
```

**2.2 Respaldo de Base de Datos Completa**

```bash
# Respaldo en formato custom (comprimido)
pg_dump -U postgres -Fc bd_lab > bd_lab_completo.dump

# Respaldo en formato SQL plano
pg_dump -U postgres -Fp bd_lab > bd_lab_completo.sql

# Comparar tamaños
ls -lh
```

**2.3 Verificar Integridad del Respaldo**

```bash
# Listar contenido del backup
pg_restore --list clientes_backup.dump

# Listar contenido del backup completo
pg_restore --list bd_lab_completo.dump | head -n 20
```

**📊 Resultado esperado:**
- Archivo `.dump` más pequeño que `.sql` (compresión)
- Lista de objetos respaldados visible

**✅ Checkpoint:** ¿Tienes 3 archivos de backup creados?

---

### 🔹 Actividad 3: Simulación de Desastre (20 min)

**3.1 Simular Pérdida de Datos**

```sql
-- Conectar a la BD
psql -U postgres -d bd_lab

-- Contar registros antes
SELECT COUNT(*) FROM clientes;

-- 💥 ELIMINAR TABLA (simulando error)
DROP TABLE clientes CASCADE;

-- Intentar consultar (debe fallar)
SELECT * FROM clientes;
-- ERROR: relation "clientes" does not exist
```

**3.2 Documentar el "Desastre"**

```sql
-- Ver tablas restantes
\dt

-- Verificar que clientes ya no existe
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public';
```

**⚠️ Situación:** La tabla `clientes` ha sido eliminada. ¿Cómo la recuperamos?

**✅ Checkpoint:** ¿Confirmaste que la tabla `clientes` ya no existe?

---

### 🔹 Actividad 4: Restauración desde Respaldo (25 min)

**4.1 Restaurar Tabla Eliminada**

```bash
# Salir de psql
\q

# Restaurar tabla clientes desde backup
pg_restore -U postgres -d bd_lab -t clientes clientes_backup.dump

# Resultado esperado: mensajes de restauración
```

**4.2 Verificar Restauración**

```sql
-- Conectar nuevamente
psql -U postgres -d bd_lab

-- Verificar que la tabla existe
\dt

-- Contar registros restaurados
SELECT COUNT(*) FROM clientes;

-- Ver datos recuperados
SELECT * FROM clientes LIMIT 5;
```

**4.3 Restaurar Base de Datos Completa (Demo)**

```bash
# Eliminar BD completa (SOLO DEMO - NO EJECUTAR aún)
# dropdb -U postgres bd_lab

# Crear BD nueva
# createdb -U postgres bd_lab

# Restaurar todo desde backup
# pg_restore -U postgres -d bd_lab bd_lab_completo.dump
```

**✅ Checkpoint:** ¿Recuperaste exitosamente la tabla `clientes` con todos sus datos?

---

### 🔹 Actividad 5: Respaldo Físico con pg_basebackup (30 min)

**5.1 Preparar Configuración**

```bash
# Editar postgresql.conf
sudo nano /etc/postgresql/15/main/postgresql.conf

# Buscar y modificar:
wal_level = replica
max_wal_senders = 3
```

```bash
# Editar pg_hba.conf para replicación
sudo nano /etc/postgresql/15/main/pg_hba.conf

# Agregar línea:
# local   replication     postgres                                trust
```

```bash
# Reiniciar PostgreSQL
sudo systemctl restart postgresql
```

**5.2 Crear Respaldo Físico**

```bash
# Crear directorio para backup físico
mkdir -p /backups/basebackup

# Ejecutar pg_basebackup
pg_basebackup -U postgres -D /backups/basebackup -Fp -Xs -P

# Verificar contenido
ls -la /backups/basebackup/
```

**📊 Contenido esperado:**
- Carpetas: `base/`, `pg_wal/`, `global/`
- Archivos: `postgresql.conf`, `pg_hba.conf`, etc.

**5.3 Comparar Backups**

```bash
# Tamaño del backup lógico
du -sh /backups/bd_lab_completo.dump

# Tamaño del backup físico
du -sh /backups/basebackup/

# Listar estructura
tree /backups/ -L 2
```

**✅ Checkpoint:** ¿Creaste exitosamente el backup físico del cluster?

---

### 🔹 Actividad 6: Automatización con Crontab (20 min)

**6.1 Crear Script de Respaldo**

```bash
# Crear script
nano /backups/backup_diario.sh
```

**Contenido del script:**

```bash
#!/bin/bash
# Script de respaldo diario

FECHA=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/backups/automatico"
DB_NAME="bd_lab"

mkdir -p $BACKUP_DIR

# Respaldo con timestamp
pg_dump -U postgres -Fc $DB_NAME > $BACKUP_DIR/${DB_NAME}_${FECHA}.dump

# Eliminar backups más antiguos de 7 días
find $BACKUP_DIR -name "*.dump" -mtime +7 -delete

# Log
echo "[$FECHA] Backup completado" >> /var/log/backup_postgres.log
```

```bash
# Dar permisos de ejecución
chmod +x /backups/backup_diario.sh

# Probar script
./backups/backup_diario.sh
```

**6.2 Configurar Crontab**

```bash
# Editar crontab del usuario postgres
crontab -e

# Agregar línea (ejecutar a las 2:00 AM diario):
0 2 * * * /backups/backup_diario.sh
```

**6.3 Verificar Crontab**

```bash
# Ver tareas programadas
crontab -l

# Ver sintaxis de cron
# ┌───── minuto (0-59)
# │ ┌───── hora (0-23)
# │ │ ┌───── día del mes (1-31)
# │ │ │ ┌───── mes (1-12)
# │ │ │ │ ┌───── día de la semana (0-6, 0=domingo)
# │ │ │ │ │
# * * * * * comando
```

**Ejemplos de cron:**

| Expresión | Significado |
|-----------|-------------|
| `0 2 * * *` | Diario a las 2:00 AM |
| `0 */6 * * *` | Cada 6 horas |
| `0 0 * * 0` | Domingos a medianoche |
| `30 23 * * 1-5` | Lunes a viernes a las 11:30 PM |

**✅ Checkpoint:** ¿Configuraste correctamente el cron job?

---

### 🔹 Actividad 7: Script de Laboratorio Completo (20 min)

**7.1 Ejecutar Script Automatizado**

```bash
# Dar permisos al script
chmod +x /ruta/lab_backup_restore.sh

# Ver ayuda
./lab_backup_restore.sh help

# Ejecutar demo completo
sudo -u postgres ./lab_backup_restore.sh full
```

**7.2 Ejecutar Pasos Individuales**

```bash
# Solo crear backup
./lab_backup_restore.sh backup

# Solo simular pérdida
./lab_backup_restore.sh simulate

# Solo restaurar
./lab_backup_restore.sh restore
```

**7.3 Revisar Logs**

```bash
# Ver log de ejecuciones
tail -f /var/log/lab_backup.log

# Ver backups creados
ls -lh /backups/
```

**✅ Checkpoint:** ¿Ejecutaste exitosamente el script completo?

---

## 📊 Resumen de Comandos Importantes

### Respaldo Lógico

```bash
# Respaldar BD completa
pg_dump -U postgres -Fc bd_lab > bd_lab.dump

# Respaldar tabla específica
pg_dump -U postgres -d bd_lab -t clientes -Fc -f clientes.dump

# Respaldar en SQL plano
pg_dump -U postgres bd_lab > bd_lab.sql

# Listar contenido del backup
pg_restore --list bd_lab.dump
```

### Restauración

```bash
# Restaurar BD completa
pg_restore -U postgres -d bd_lab bd_lab.dump

# Restaurar tabla específica
pg_restore -U postgres -d bd_lab -t clientes clientes.dump

# Restaurar desde SQL plano
psql -U postgres -d bd_lab < bd_lab.sql
```

### Respaldo Físico

```bash
# Backup del cluster completo
pg_basebackup -U postgres -D /ruta/destino -Fp -Xs -P

# Verificar integridad
pg_controldata /ruta/destino
```

### Automatización

```bash
# Editar crontab
crontab -e

# Ver tareas programadas
crontab -l

# Ejemplo: backup diario a las 2 AM
0 2 * * * /backups/backup_diario.sh
```

---

## 🔍 Troubleshooting Común

### Error: "permission denied"

```bash
# Verificar permisos del directorio
sudo chown -R postgres:postgres /backups
sudo chmod 700 /backups
```

### Error: "database does not exist"

```bash
# Verificar BDs disponibles
psql -U postgres -l

# Crear BD si no existe
createdb -U postgres bd_lab
```

### Error: "no space left on device"

```bash
# Verificar espacio en disco
df -h

# Limpiar backups antiguos
find /backups -name "*.dump" -mtime +30 -delete
```

### Backup corrupto

```bash
# Verificar integridad
pg_restore --list archivo.dump

# Si falla, crear nuevo backup
pg_dump -U postgres -Fc bd_lab > nuevo_backup.dump
```

---

## 📚 Recursos Adicionales

### Documentación Oficial

- [pg_dump Documentation](https://www.postgresql.org/docs/15/app-pgdump.html)
- [pg_restore Documentation](https://www.postgresql.org/docs/15/app-pgrestore.html)
- [pg_basebackup Documentation](https://www.postgresql.org/docs/15/app-pgbasebackup.html)

### Crontab

- [Crontab Guru](https://crontab.guru/) - Generador de expresiones cron
- [Cron Best Practices](https://sanctum.geek.nz/arabesque/cron-best-practices/)

---

## 🎓 Conclusiones de la Clase

Hoy aprendiste:

✅ La diferencia entre respaldos lógicos y físicos  
✅ Cómo usar `pg_dump` y `pg_restore` para respaldos selectivos  
✅ Cómo implementar `pg_basebackup` para respaldo completo del cluster  
✅ Técnicas de recuperación ante pérdida de datos  
✅ Automatización de respaldos con cron  

**Recuerda:** Un DBA profesional siempre tiene un plan de respaldo. ¡Ahora tú también! 🛡️

---

## ❓ Preguntas Frecuentes

**¿Cuándo usar pg_dump vs pg_basebackup?**

- **pg_dump**: Respaldos selectivos, migración entre versiones, backup de objetos específicos
- **pg_basebackup**: Respaldo completo, réplica, recuperación total del servidor

**¿Qué formato de pg_dump es mejor?**

- **Custom (-Fc)**: Mejor opción general (comprimido, flexible, restauración selectiva)
- **Plain (-Fp)**: Para ver/editar SQL, compatible con cualquier cliente
- **Directory (-Fd)**: Para bases de datos muy grandes (paralelizable)

**¿Con qué frecuencia debo hacer backups?**

Depende del RPO (Recovery Point Objective) de tu organización:
- Datos críticos: Cada hora o backup continuo (WAL)
- Datos importantes: Diario
- Datos históricos: Semanal

**¿Dónde guardar los backups?**

✅ Nunca en el mismo servidor de producción  
✅ Idealmente en almacenamiento externo (NAS, S3, etc.)  
✅ Seguir regla 3-2-1: 3 copias, 2 medios diferentes, 1 offsite  

---

**¡Fin de la clase! 🎉**

