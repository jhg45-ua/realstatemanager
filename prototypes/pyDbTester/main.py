import tkinter as tk
from tkinter import ttk
import mysql.connector

from modules.dynamic_form import *
from modules.insert_modules import *
from modules.test_module import testDbConnection
from config import db_config

def conectar_bd():
    return mysql.connector.connect(**db_config)

testDbConnection(db_config)

# Configuración de la interfaz gráfica
root = tk.Tk()
root.title("Gestión de Base de Datos")
root.minsize(350, 350)
root.maxsize(350, 350)

# Menú desplegable para seleccionar la tabla
tabla_seleccionada = tk.StringVar()
tablas = ["Users", "Owners", "MaintenanceCompanies", "Operators(WIP)", "Apartments(WIP)", "Incidents(WIP)"]
menu_tablas = ttk.Combobox(root, textvariable=tabla_seleccionada)
menu_tablas['values'] = tablas

# Establecer la primera opción como seleccionada
if tablas:
    tabla_seleccionada.set(tablas[0])

menu_tablas.pack(pady=10)

# Frame para contener el formulario dinámico
frame_dynamic = ttk.Frame(root)
frame_dynamic.pack()

# Función para mostrar u ocultar widgets según la tabla seleccionada
def mostrar_formulario(event):
    global frame_dynamic, entries_dynamic
    tabla = tabla_seleccionada.get()
    # Ocultar el frame actual
    frame_dynamic.pack_forget()
    # Crear un nuevo frame con el formulario dinámico
    frame_dynamic, entries_dynamic = create_dynamic_form(root, tabla, conectar_bd)
    frame_dynamic.pack()

menu_tablas.bind("<<ComboboxSelected>>", mostrar_formulario)

# Función para agregar datos
def agregar_datos():
    tabla = tabla_seleccionada.get()
    if tabla == "Users":
        insert_user(conectar_bd, entries_dynamic)
    elif tabla == "Owners":
        insert_owner(conectar_bd, entries_dynamic)
    elif tabla == "MaintenanceCompanies":
        insert_maintenance_company(conectar_bd, entries_dynamic)
    # Añadir más condiciones para otras tablas si es necesario

# Botón para agregar datos
btn_agregar = tk.Button(root, text="Agregar Datos", command=agregar_datos)
btn_agregar.pack(pady=10)

root.mainloop()