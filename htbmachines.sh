#!/bin/bash

#Colours
greenColour="\e[0;32m\033[1m"
endColour="\033[0m\e[0m"
redColour="\e[0;31m\033[1m"
blueColour="\e[0;34m\033[1m"
yellowColour="\e[0;33m\033[1m"
purpleColour="\e[0;35m\033[1m"
turquoiseColour="\e[0;36m\033[1m"
grayColour="\e[0;37m\033[1m"

function ctrl_c() {
    echo -e "\n\n${redColour}[!] Saliendo...${endColour}\n"
    tput cnorm && exit 1
}

#Ctrl+C
trap ctrl_c int

# Variables globales
main_url="https://htbmachines.github.io/bundle.js"

function helpPanel() {
    echo -e "\n${yellowColour}[+]${endColour}${grayColour} Uso: ${endColour}"
    echo -e "\t${yellowColour}u)${endColour}${grayColour} Descargar o actualizar archivos necesarios${endColour}"
    echo -e "\t${yellowColour}m)${endColour}${grayColour} Buscar por nombre de maquina ${endColour}"
    echo -e "\t${yellowColour}d)${endColour}${grayColour} Buscar maquina por nivel de dificultad ${endColour}"
    echo -e "\t${yellowColour}o)${endColour}${grayColour} Buscar maquina por sistema operativo ${endColour}"
    echo -e "\t${yellowColour}s)${endColour}${grayColour} Buscar maquina por skill${endColour}"
    echo -e "\t${yellowColour}y)${endColour}${grayColour} Enlace de resolucion de la maquina ${endColour}"
    echo -e "\t${yellowColour}i)${endColour}${grayColour} Buscar por direccion IP ${endColour}"
    echo -e "\t${yellowColour}h)${endColour}${grayColour} Mostrar este panel de ayuda ${endColour}\n"
}

function updateFiles() {
    if [ ! -f bundle.js ]; then
        tput civis
        echo -e "\n${yellowColour}[+]${endColour}${grayColour} Descargando archivos necesarios${endColour}"
        curl -s $main_url >bundle.js
        js-beautify bundle.js | sponge bundle.js
        echo -e "\n${yellowColour}[+]${endColour}${grayColour} Todos los archivos han sido descargados${endColour}"
        tput cnorm
    else
        tput civis
        echo -e "\n${yellowColour}[+]${endColour}${grayColour} Comprobando posibles actualizaciones...${endColour}"
        sleep 2
        curl -s $main_url >bundle_temp.js
        js-beautify bundle_temp.js | sponge bundle_temp.js
        md5_temp_value=$(md5sum bundle_temp.js | awk '{print $1}')
        md5_original_value=$(md5sum bundle.js | awk '{print $1}')

        if [ "$md5_temp_value" == "$md5_original_value" ]; then
            echo -e "\n$yellowColour[+]${endColour}${grayColour} No hay actualizaciones...${endColour}"
            rm bundle_temp.js
        else
            echo -e "\n${yellowColour}[+]${endColour}${blueColour} Hay actualizaciones disponibles...${endColour}"
            rm bundle.js && mv bundle_temp.js bundle.js
            sleep 2
            echo -e "\n${yellowColour}[+]${endColour}${greenColour} Todo en orden, Estamos al dia ${endColour}${yellowColour}:D ${endColour}"
            sleep 1
        fi
        tput cnorm

    fi
}

function searchMachine() {
    machineName="$1"

    machineName_checker="$(cat bundle.js | awk "/name: \"$machineName\"/,/resuelta:/" | grep -vE "id:|sku:|resuelta" | tr -d '"' | tr -d ',' | sed 's/^ *//')"
    if [ "$machineName_checker" ]; then

        echo -e "\n${yellowColour}[+]${endColour}${grayColour} Listando especificaciones de la maquina:${endColour}${purpleColour} $machineName${endColour}\n"
        cat bundle.js | awk "/name: \"$machineName\"/,/resuelta:/" | grep -vE "id:|sku:|resuelta" | tr -d '"' | tr -d ',' | sed 's/^ *//'
    else
        echo -e "\n${redColour}[!] Maquina no existe ${endColour}\n"
    fi
}

function searchIP() {
    ipAddress="$1"
    machineName="$(cat bundle.js | grep "ip: \"$ipAddress\"" -B 3 | grep "name: " | awk 'NF{print $NF}' | tr -d '"' | tr -d ',')"
    if [ "$machineName" ]; then

        echo -e "\n${yellowColour}[+]${endColour}${grayColour} IP correspondiente a la maquina:${endColour}${blueColour} $ipAddress${endColour} ${grayColour}es ${endColour}${purpleColour}$machineName${endColour}"

        searchMachine $machineName
    else
        echo -e "\n${redColour}[!] Direccion IP no existe ${endColour}\n"
    fi
}
function getYoutubeLink() {
    #cat bundle.js | awk "/name: \"Tentacle\"/,/resuelta:/" | grep -vE "id:|sku|resuelta" | tr -d ',' | tr -d '"' | sed 's/^ *//' | grep youtube | awk 'NF{print $NF}'
    machineName="$1"

    youtubeLink="$(cat bundle.js | awk "/name: \"$machineName\"/,/resuelta:/" | grep -vE "id:|sku:|resuelta" | tr -d '"' | tr -d ',' | sed 's/^ *//' | grep youtube | awk 'NF{print $NF}')"

    if [ $youtubeLink ]; then
        echo -e "\n${redColour}[!] El tutorial de resolucion lo puedes encontrar en el siguiente enlace: ${endColour}${blueColour}$youtubeLink${endColour}\n"

    else
        echo -e "\n${redColour}[!] Maquina no existe ${endColour}\n"
    fi
}

function getMachineDificult() {
    dificult="$1"

    result_check="$(cat bundle.js | grep "dificultad: \"$dificult\"" -B 5 | grep "name" | awk 'NF{print $NF}' | tr -d '"' | tr -d ',' | column)"

    if [ "$result_check" ]; then
        echo -e "\n${blueColour}[!] Listando maquinas de dificultad: ${endColour}${yellowColour}$dificult${endColour}\n"
        cat bundle.js | grep "dificultad: \"$dificult\"" -B 5 | grep "name:" | awk 'NF{print $NF}' | tr -d '"' | tr -d ',' | column
    else
        echo -e "\n${redColour}[!] Opcion no valida ${endColour}\n"
    fi

}
# podemos jugar mas adelante con los colores por ejemplo si quieres que para sistema Linux tenga un color o bien para Windows otro
function getOSMachines() {
    os="$1"

    os_results="$(cat bundle.js | grep "so: \"$os\"" -B 5 | grep "name:" | awk 'NF{print $NF}' | tr -d '"' | tr -d ',' | column)"

    if [ "$os_results" ]; then
        echo -e "\n${blueColour}[!] Listando Maquinas con sistemar operativo${endColour} ${greenColour} $os ${endColour}\n"
        cat bundle.js | grep "so: \"$os\"" -B 5 | grep "name:" | awk 'NF{print $NF}' | tr -d '"' | tr -d ',' | column

    else
        echo -e "\n${redColour}[!] Sistemas no encontrados ${endColour}\n"
    fi

}

function getOSDificultMachines() {
    dificult="$1"
    os="$2"
    check_results="$(cat bundle.js | grep "so: \"$os\"" -C 4 | grep "dificultad: \"$dificult\"" -B 5 | grep "name: " | awk 'NF{print $NF}' | tr -d '"' | tr -d ',' | column)"

    if [ "$check_results" ]; then
        echo -e "\n${grayColour}[!] Listando Maquinas de grado${endColour}${yellowColour} $dificult ${endColour} ${grayColour} con sistema${endColour}${purpleColour} $os ${endColour}\n"
        cat bundle.js | grep "so: \"Linux\"" -C 4 | grep "dificultad: \"Fácil\"" -B 5 | grep "name:" | awk 'NF{print $NF}' | tr -d '"' | tr -d ',' | column

    else
        echo -e "\n${redColour} [!] argumentos no validos ${endColour}\n"
    fi

}
function getSkill() {
    skill="$1"

    echo -e "\n [!] Listando Maquinas con Skills: $skill \n"
    sleep 1
    check_skill="$(cat bundle.js | grep "skills:" -B 6 | grep "$skill" -i -B 6 | grep "name:" | awk 'NF{print $NF}' | tr -d '"' | tr -d ',' | column)"

    if [ "$check_skill" ]; then
        cat bundle.js | grep "skills:" -B 6 | grep "$skill" -i -B 6 | grep "name:" | awk 'NF{print $NF}' | tr -d '"' | tr -d ',' | column
    else
        echo -e "\n${redColour}[!] Skill invalida ${endColour}\n"

    fi

}

# Indicadores
declare -i parameter_counter=0

#comodines de unificacion
declare -i comodin_dificult=0
declare -i comodin_os=0

while getopts "m:ui:y:d:o:s:h" arg; do
    case $arg in
    m)
        machineName="$OPTARG"
        let parameter_counter+=1
        ;;
    u) let parameter_counter+=2 ;;
    i)
        ipAddress="$OPTARG"
        let parameter_counter+=3
        ;;
    y)
        machineName="$OPTARG"
        let parameter_counter+=4
        ;;
    d)
        dificult="$OPTARG"
        comodin_dificult=1
        let parameter_counter+=5
        ;;
    o)
        os="$OPTARG"
        comodin_os=1
        let parameter_counter+=6
        ;;
    s)
        skill="$OPTARG"
        let parameter_counter+=7
        ;;
    h) ;;
    esac
done

if [ $parameter_counter -eq 1 ]; then
    searchMachine $machineName
elif [ $parameter_counter -eq 2 ]; then
    updateFiles
elif [ $parameter_counter -eq 3 ]; then
    searchIP $ipAddress
elif [ $parameter_counter -eq 4 ]; then
    getYoutubeLink $machineName
elif [ $parameter_counter -eq 5 ]; then
    getMachineDificult $dificult
elif [ $parameter_counter -eq 6 ]; then
    getOSMachines $os
elif [ $parameter_counter -eq 7 ]; then
    getSkill "$skill"
elif [ $comodin_dificult -eq 1 ] && [ $comodin_os -eq 1 ]; then
    getOSDificultMachines $dificult $os
else

    helpPanel
fi
