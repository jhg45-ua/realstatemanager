// Documentación de Relaciones entre Modelos de Base de Datos
// Este archivo documenta las relaciones entre todos los modelos en la app de gestión inmobiliaria

/*
Relaciones del Esquema de Base de Datos:

1. USERS (Tabla base para todos los tipos de usuario)
   - userId (Clave Primaria)
   - name, email, password
   - userType (enum: owner, company, operator)
   - creationDate, updateDate

2. OWNERS (Extiende Users)
   - ownerId (Clave Primaria)
   - address, phone
   - userId -> USERS.userId (Clave Foránea)

3. MAINTENANCE_COMPANIES (Extiende Users)
   - companyId (Clave Primaria)
   - companyName, address, phone
   - userId -> USERS.userId (Clave Foránea)

4. OPERATORS (Extiende Users)
   - operatorId (Clave Primaria)
   - phone
   - userId -> USERS.userId (Clave Foránea)
   - companyId -> MAINTENANCE_COMPANIES.companyId (Clave Foránea)

5. APARTMENTS
   - apartmentId (Clave Primaria)
   - nickname, address
   - rentType (enum: rental, sale, both)
   - ownerId -> OWNERS.ownerId (Clave Foránea)

6. INCIDENTS
   - incidentId (Clave Primaria)
   - description
   - state (enum: open, inProgress, resolved, closed)
   - reportDate, resolveDate
   - apartmentId -> APARTMENTS.apartmentId (Clave Foránea)
   - companyId -> MAINTENANCE_COMPANIES.companyId (Clave Foránea)
   - operatorId -> OPERATORS.operatorId (Clave Foránea)

Resumen de Relaciones:
- Los usuarios tienen diferentes roles (Propietario, Empresa, Operador)
- Los propietarios pueden tener múltiples apartamentos
- Los apartamentos pueden tener múltiples incidentes
- Las empresas de mantenimiento pueden manejar múltiples incidentes
- Los operadores trabajan para empresas de mantenimiento y manejan incidentes
- Cada incidente está asignado a un apartamento, una empresa y un operador
*/
