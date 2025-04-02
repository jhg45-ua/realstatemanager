from tkinter import messagebox

def insert_user(conectar_bd, entries_dynamic):
    try:
        conn = conectar_bd()
        cursor = conn.cursor()
        nombre = entries_dynamic["Nombre"].get()
        email = entries_dynamic["Email"].get()
        contraseña = entries_dynamic["Contraseña"].get()
        tipo_usuario = entries_dynamic["Tipo de Usuario"].get()
        cursor.execute("""
            INSERT INTO Users (nombre, email, contraseña, tipo_usuario)
            VALUES (%s, %s, %s, %s)
        """, (nombre, email, contraseña, tipo_usuario))
        conn.commit()
        messagebox.showinfo("Éxito", "Usuario agregado correctamente")
    except Exception as e:
        messagebox.showerror("Error", f"No se pudo agregar el usuario: {e}")
    finally:
        cursor.close()
        conn.close()

def insert_owner(conectar_bd, entries_dynamic):
    try:
        conn = conectar_bd()
        cursor = conn.cursor()
        user_id = entries_dynamic["Seleccionar Usuario"].get().split("(ID: ")[1].split(")")[0]
        direccion = entries_dynamic["Dirección"].get()
        telefono = entries_dynamic["Teléfono"].get()
        cursor.execute("""
            INSERT INTO Owners (propietario_id, direccion, telefono)
            VALUES (%s, %s, %s)
        """, (user_id, direccion, telefono))
        conn.commit()
        messagebox.showinfo("Éxito", "Propietario agregado correctamente")
    except Exception as e:
        messagebox.showerror("Error", f"No se pudo agregar el propietario: {e}")
    finally:
        cursor.close()
        conn.close()

def insert_maintenance_company(conectar_bd, entries_dynamic):
    try:
        conn = conectar_bd()
        cursor = conn.cursor()
        empresa_id = entries_dynamic["Seleccionar Usuario"].get().split("(ID: ")[1].split(")")[0]
        nombre_empresa = entries_dynamic["Nombre Empresa"].get()
        direccion = entries_dynamic["Dirección"].get()
        telefono = entries_dynamic["Teléfono"].get()
        cursor.execute("""
            INSERT INTO MaintenanceCompanies (empresa_id, nombre_empresa, direccion, telefono)
            VALUES (%s, %s, %s, %s)
        """, (empresa_id, nombre_empresa, direccion, telefono))
        conn.commit()
        messagebox.showinfo("Éxito", "Empresa de mantenimiento agregada correctamente")
    except Exception as e:
        messagebox.showerror("Error", f"No se pudo agregar la empresa de mantenimiento: {e}")
    finally:
        cursor.close()
        conn.close()
