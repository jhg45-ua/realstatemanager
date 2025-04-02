import mysql.connector

# Test MariaDB Server connection
def testDbConnection(db_config):
    db_conect = mysql.connector.connect(**db_config)

    if db_conect.is_connected():
        print("Conexión exitosa a MariaDB")
        db_conect.close()

