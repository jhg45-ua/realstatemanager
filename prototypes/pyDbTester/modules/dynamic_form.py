import tkinter as tk
from tkinter import ttk, messagebox

# Estructura de los campos para cada tabla
form_structures = {
    "Users": [
        ("Nombre", "entry"),
        ("Email", "entry"),
        ("Contraseña", "entry", "password"),
        ("Tipo de Usuario", "combobox", ['propietario', 'empresa', 'operario'])
    ],
    "Owners": [
        ("Seleccionar Usuario", "combobox_dynamic"),
        ("Dirección", "entry"),
        ("Teléfono", "entry")
    ],
    "MaintenanceCompanies": [
        ("Seleccionar Usuario", "combobox_dynamic"),
        ("Nombre Empresa", "entry"),
        ("Dirección", "entry"),
        ("Teléfono", "entry")
    ],
    "Operators": [
        ("Seleccionar Empresa", "combobox_dynamic"),
        ("Nombre", "entry"),
        ("Teléfono", "entry")
    ],
    "Apartments": [
        ("Seleccionar Propietario", "combobox_dynamic"),
        ("Apodo", "entry"),
        ("Dirección", "entry"),
        ("Tipo de Alquiler", "combobox", ['corto_plazo', 'largo_plazo'])
    ],
    "Incidents": [
        ("Seleccionar Apartamento", "combobox_dynamic"),
        ("Descripción", "text"),
        ("Estado", "combobox", ['pendiente', 'en_proceso', 'resuelto']),
        ("Fecha de Reporte", "entry"),
        ("Fecha de Resolución", "entry"),
        ("Seleccionar Empresa", "combobox_dynamic"),
        ("Seleccionar Operario", "combobox_dynamic")
    ]
}

def create_dynamic_form(root, table_name, conectar_bd):
    frame = ttk.Frame(root)
    entries = {}

    for label, widget_type, *args in form_structures[table_name]:
        tk.Label(frame, text=label).pack()
        if widget_type == "entry":
            entry = tk.Entry(frame)
            entry.pack()
            entries[label] = entry
        elif widget_type == "combobox":
            var = tk.StringVar()
            combobox = ttk.Combobox(frame, textvariable=var)
            combobox['values'] = args[0]
            combobox.pack()
            entries[label] = combobox
        elif widget_type == "combobox_dynamic":
            var = tk.StringVar()
            combobox = ttk.Combobox(frame, textvariable=var)
            combobox.pack()
            entries[label] = combobox
            # Aquí deberías cargar dinámicamente los valores según la tabla
            load_dynamic_combobox_values(combobox, table_name, conectar_bd)
        elif widget_type == "text":
            text = tk.Text(frame, height=5, width=40)
            text.pack()
            entries[label] = text

    return frame, entries

def load_dynamic_combobox_values(combobox, table_name, conectar_bd):
    # Aquí debes implementar la lógica para cargar los valores dinámicos
    # según la tabla seleccionada. Por ejemplo, cargar usuarios, empresas, etc.
    if table_name == "Owners":
        users = get_users(conectar_bd, 'propietario')
        combobox['values'] = [f"{user[1]} (ID: {user[0]})" for user in users]
        if users:
            combobox.set(combobox['values'][0])
    elif table_name == "MaintenanceCompanies":
        users = get_users(conectar_bd, 'empresa')
        combobox['values'] = [f"{user[1]} (ID: {user[0]})" for user in users]
        if users:
            combobox.set(combobox['values'][0])
    # Añadir más lógica para otras tablas según sea necesario

def get_users(conectar_bd, tipo_usuario):
    try:
        conn = conectar_bd()
        cursor = conn.cursor()
        cursor.execute("SELECT user_id, nombre FROM Users WHERE tipo_usuario = %s", (tipo_usuario,))
        users = cursor.fetchall()
        return users
    except Exception as e:
        messagebox.showerror("Error", f"No se pudo obtener la lista de usuarios: {e}")
    finally:
        cursor.close()
        conn.close()
