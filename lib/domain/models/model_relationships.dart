// Documentation of relationships between database models
// This file documents the relationships between all models in the real estate management app

/*
Relationships in the database schema:

1. USERS (Tabla base para todos los tipos de usuario)
   - userId (Clave Primaria)
   - name, email, password
   - userType (enum: owner, company, operator)
   - creationDate, updateDate

2. OWNERS (Extends Users)
   - ownerId (Clave Primaria)
   - address, phone
   - userId -> USERS.userId (Clave Foránea)

3. MAINTENANCE_COMPANIES (Extends Users)
   - companyId (Clave Primaria)
   - companyName, address, phone
   - userId -> USERS.userId (Clave Foránea)

4. OPERATORS (Extends Users)
   - operatorId (Clave Primaria)
   - phone
   - userId -> USERS.userId (Clave Foránea)
   - companyId -> MAINTENANCE_COMPANIES.companyId (Clave Foránea)

5. APARTMENTS (Extends Users)
   - apartmentId (Clave Primaria)
   - nickname, address
   - rentType (enum: rental, sale, both)
   - ownerId -> OWNERS.ownerId (Clave Foránea)

6. INCIDENTS (Extends Users)
   - incidentId (Clave Primaria)
   - description
   - state (enum: open, inProgress, resolved, closed)
   - reportDate, resolveDate
   - apartmentId -> APARTMENTS.apartmentId (Clave Foránea)
   - companyId -> MAINTENANCE_COMPANIES.companyId (Clave Foránea)
   - operatorId -> OPERATORS.operatorId (Clave Foránea)

Summary of Relationships:
- Users have different roles (Owner, Company, Operator)
- Owners can have multiple apartments
- Apartments can have multiple incidents
- Maintenance companies can handle multiple incidents
- Operators work for maintenance companies and handle incidents
- Each incident is assigned to an apartment, a company and an operator
*/
