#!/bin/bash

# se define la funcion ctrl + c para cancelar el proceso de escaneo
function ctrl_c() {
    echo -e "\n\n[!] Saliendo...\n"
    exit 1
}

# Ctrl+C
trap ctrl_c INT

# Bucle para escanear puertos
for port in $(seq 1 65535); do

    # Probar conexión al puerto
    (echo '' >/dev/tcp/192.168.236.128/$port) 2>/dev/null && echo "[+ $port - OPEN]"
done

#/dev/tcp/host/port

# Bash tiene una característica especial donde puedes intentar conectarte a un puerto TCP usando esta sintaxis.
# Si la conexión sí se puede abrir, Bash devuelve éxito.
# Si no se puede abrir, devuelve error.
# Envía una línea vacía al puerto (no importa el contenido, solo abrir la conexión importa).
# 2>/dev/null - Esto redirige los errores estándar a nada, es decir: No muestra mensajes de error por puertos cerrados.
#  && echo "[+ $port - OPEN]"
# Esto significa:
# Si la conexión fue exitosa (puerto abierto), entonces imprime: [+ <puerto> - OPEN]
#
#
