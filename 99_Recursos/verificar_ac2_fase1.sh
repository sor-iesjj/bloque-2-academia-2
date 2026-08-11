#!/bin/bash
# =============================================================================
# BOOCHAN ACADEMY (ISC DHCP) - Verificacion del apartado Fase 1
# =============================================================================
# Modulo: SOR - Sistemas Operativos en Red · 2.º SMR · IES Jorge Juan (Alicante)
# Proyecto Final del Bloque 2 · Academia 2 (ISC DHCP)
#
# QUE HACE: comprueba que la maquina servidora de Boochan Academy tiene nombre,
#           direccion fija, acceso remoto y el servidor ISC DHCP funcionando
#           con sus reservas y DDNS. No modifica NADA. Solo lee.
#
# USO:
#   chmod +x verificar_ac2_fase1.sh
#   sudo ./verificar_ac2_fase1.sh
#
# El informe se guarda en verificacion-academia-base.txt, en la carpeta actual.
# Escenario completo: ../00_El_Cliente_Boochan_Academy.md
#
# ---------------------------------------------------------------------------
# ESTE VERIFICADOR NO TE DA EL ARREGLO. A PROPOSITO.
# Los del bloque te decian el comando exacto para reparar cada fallo. Este te
# dice QUE esta mal y POR QUE importa. El COMO es tu trabajo: esto es un
# proyecto evaluable, no una practica guiada.
# ---------------------------------------------------------------------------
# =============================================================================

# Sin 'set -e' A PROPOSITO: si una comprobacion falla queremos seguir con el
# resto. Un verificador que aborta al primer fallo solo cuenta el primero.

INFORME="verificacion-academia-base.txt"
FALLOS=0
AVISOS=0

# --- Los datos de la academia. Si cambian, se cambian AQUI --------------------
NOMBRE_ESPERADO="srv-academia"
IP_ESPERADA="172.20.10.5"
RED_ESPERADA="172.20.10."
PREFIJO_ESPERADO="24"

V='\033[0;32m'; R='\033[0;31m'; A='\033[0;33m'; N='\033[0m'
ok()    { echo -e "${V}[OK]   ${N} $1"; echo "[OK]    $1" >> "$INFORME"; }
fallo() { echo -e "${R}[FALLO]${N} $1"; echo "[FALLO] $1" >> "$INFORME"; FALLOS=$((FALLOS+1)); }
aviso() { echo -e "${A}[AVISO]${N} $1"; echo "[AVISO] $1" >> "$INFORME"; AVISOS=$((AVISOS+1)); }
info()  { echo "        $1"; echo "        $1" >> "$INFORME"; }

if [ "$EUID" -ne 0 ]; then
    echo "ERROR: ejecutalo con sudo   ->   sudo ./verificar_ac2_fase1.sh"
    exit 1
fi

{
  echo "============================================================"
  echo " PROYECTO FINAL B2 - BOOCHAN ACADEMY (ISC DHCP)"
  echo " Verificacion del apartado Fase 1: aulas, servidor y DHCP"
  echo " Fecha:    $(date '+%Y-%m-%d %H:%M:%S')"
  echo " Maquina:  $(hostname)"
  echo "============================================================"
} > "$INFORME"
cat "$INFORME"

# =============================================================================
# BLOQUE A - IDENTIDAD DE LA MAQUINA
# =============================================================================
# El nombre de un servidor vive en mas de un sitio. Que uno diga una cosa y
# otro diga otra es una fuente de problemas que aparece semanas despues.
echo "" | tee -a "$INFORME"
echo "--- A. Identidad de la maquina ---" | tee -a "$INFORME"

HN=$(hostname)
if [ "$HN" = "$NOMBRE_ESPERADO" ]; then
    ok "A1. La maquina se llama '$NOMBRE_ESPERADO'"
else
    fallo "A1. La maquina se llama '$HN' y deberia llamarse '$NOMBRE_ESPERADO'"
    info "     El nombre acordado con el cliente esta en el punto 9 del escenario."
fi

if grep -qx "$NOMBRE_ESPERADO" /etc/hostname 2>/dev/null; then
    ok "A2. /etc/hostname coincide con el nombre actual"
else
    fallo "A2. /etc/hostname NO dice '$NOMBRE_ESPERADO'"
    info "     El nombre de ahora se pierde en el proximo arranque."
fi

if grep -qE "^[0-9].*[[:space:]]$NOMBRE_ESPERADO([[:space:]]|$)" /etc/hosts 2>/dev/null; then
    ok "A3. /etc/hosts tiene una entrada para '$NOMBRE_ESPERADO'"
else
    aviso "A3. /etc/hosts no resuelve '$NOMBRE_ESPERADO' localmente"
    info "     No es fatal hoy, pero varios servicios se resuelven a si mismos."
fi

# =============================================================================
# BLOQUE B - LA DIRECCION, Y QUE SEA PERSISTENTE
# =============================================================================
# "Lo he cambiado" no es lo mismo que "se quedara cambiado". Este bloque mira
# las dos cosas por separado: lo que hay ahora y lo que habra tras reiniciar.
echo "" | tee -a "$INFORME"
echo "--- B. Direccion de red ---" | tee -a "$INFORME"

if ip -4 addr show | grep -q "inet $IP_ESPERADA/$PREFIJO_ESPERADO"; then
    ok "B1. La maquina tiene AHORA la direccion $IP_ESPERADA/$PREFIJO_ESPERADO"
else
    ACTUALES=$(ip -4 -o addr show scope global | awk '{print $4}' | tr '\n' ' ')
    fallo "B1. No tiene $IP_ESPERADA/$PREFIJO_ESPERADO. Tiene:${ACTUALES:- ninguna}"
    info "     La direccion del servidor la fijo el cliente. No es negociable."
fi

IFAZ=$(ip -4 -o addr show | grep "$IP_ESPERADA" | awk '{print $2}' | head -1)
if [ -n "$IFAZ" ]; then
    info "     Esa direccion esta en la interfaz: $IFAZ"
fi

# Persistencia: la direccion tiene que estar ESCRITA en la configuracion,
# no solo puesta en memoria.
if grep -rqs "$IP_ESPERADA" /etc/netplan/ 2>/dev/null; then
    ok "B2. La direccion esta escrita en la configuracion de red (/etc/netplan)"
else
    fallo "B2. $IP_ESPERADA no aparece en /etc/netplan"
    info "     La direccion de hoy no sobrevivira al proximo arranque."
    info "     Una configuracion que no sobrevive a un reinicio NO esta hecha."
fi

# El SERVIDOR no pide IP por DHCP: la tiene fija. Pero si alguna interfaz
# lo hace (tipicamente la de salida a internet), justificalo.
if grep -rqs "dhcp4:[[:space:]]*true" /etc/netplan/ 2>/dev/null; then
    aviso "B3. Alguna interfaz pide direccion por DHCP"
    info "     Puede ser correcto (la salida a internet) o puede ser el fallo"
    info "     que el cliente te conto: 'cada vez que se iba la luz cambiaba'."
    info "     Mira CUAL de las dos interfaces lo tiene y justificalo en el video."
else
    ok "B3. Ninguna interfaz pide direccion por DHCP"
fi

# =============================================================================
# BLOQUE C - CONECTIVIDAD: SON DOS PRUEBAS, NO UNA
# =============================================================================
# Llegar a internet y llegar a la red de las aulas son cosas distintas y se
# comprueban por separado. Un servidor puede tener una y no la otra.
echo "" | tee -a "$INFORME"
echo "--- C. Conectividad ---" | tee -a "$INFORME"

if ip route | grep -q "^default"; then
    ok "C1. Hay ruta por defecto (salida hacia fuera de la red local)"
else
    fallo "C1. NO hay ruta por defecto - la maquina no puede salir a internet"
    info "     Sin salida no podras instalar ni actualizar nada."
fi

if ping -c 2 -W 2 8.8.8.8 >/dev/null 2>&1; then
    ok "C2. Hay conectividad hacia internet"
else
    aviso "C2. No responde 8.8.8.8 - puede ser la red del centro, o tu configuracion"
    info "     Compruebalo tu: sin internet no se instalan paquetes."
fi

if ip route | grep -q "$RED_ESPERADA"; then
    ok "C3. La maquina tiene ruta hacia la red del laboratorio ($RED_ESPERADA0/24)"
else
    fallo "C3. No hay ruta hacia $RED_ESPERADA0/24 - los equipos de aula no llegarian"
fi

if getent hosts archive.ubuntu.com >/dev/null 2>&1; then
    ok "C4. La resolucion de nombres de internet funciona"
else
    aviso "C4. No se resuelve archive.ubuntu.com"
    info "     Ojo: en la Fase 2 el servidor pasa a resolver por si mismo."
    info "     Si eso ya esta hecho, comprueba que su reenvio funciona."
fi

# =============================================================================
# BLOQUE D - ADMINISTRACION REMOTA
# =============================================================================
# El cliente no te ha pedido esto con estas palabras, pero lo pidio: "que no
# tengas que bajar al cuartito". Un servidor sin acceso remoto no se administra.
echo "" | tee -a "$INFORME"
echo "--- D. Administracion remota ---" | tee -a "$INFORME"

if systemctl is-active ssh >/dev/null 2>&1 || systemctl is-active sshd >/dev/null 2>&1; then
    ok "D1. El servicio de acceso remoto esta activo"
else
    fallo "D1. El servicio de acceso remoto NO esta activo"
    info "     Sin el, este servidor solo se administra con la ventana de la VM."
fi

if systemctl is-enabled ssh >/dev/null 2>&1 || systemctl is-enabled sshd >/dev/null 2>&1; then
    ok "D2. Y arrancara solo en el proximo inicio"
else
    fallo "D2. El acceso remoto NO esta habilitado para el arranque"
    info "     Hoy funciona. Manana, tras reiniciar, no. Y no eliges tu cuando"
    info "     se reinicia un servidor."
fi

if ss -tlnp 2>/dev/null | grep -q ":22 "; then
    ok "D3. Hay algo escuchando en el puerto 22"
else
    fallo "D3. Nadie escucha en el puerto 22"
fi

# =============================================================================
# BLOQUE E - ESTADO DEL SISTEMA
# =============================================================================
echo "" | tee -a "$INFORME"
echo "--- E. Estado del sistema ---" | tee -a "$INFORME"

LIBRE_MB=$(df -Pm / | awk 'NR==2 {print $4}')
if [ "${LIBRE_MB:-0}" -ge 12000 ]; then
    ok "E1. Espacio libre en /: ${LIBRE_MB} MB (suficiente para la Fase 4)"
elif [ "${LIBRE_MB:-0}" -ge 6000 ]; then
    aviso "E1. Espacio libre en /: ${LIBRE_MB} MB - justo para lo que viene"
    info "     En la Fase 4 tienes que crear los espacios de almacenamiento."
    info "     Calcula sus tamanos con este numero delante, no a ojo."
else
    fallo "E1. Solo quedan ${LIBRE_MB} MB libres en / - te vas a quedar sin sitio"
fi

RAM_MB=$(free -m | awk '/^Mem:/ {print $2}')
if [ "${RAM_MB:-0}" -ge 3500 ]; then
    ok "E2. Memoria: ${RAM_MB} MB"
else
    aviso "E2. Memoria: ${RAM_MB} MB - esta maquina va a ser controlador de dominio"
    info "     Justifica en el video por que crees que le basta."
fi

if [ -f /var/run/reboot-required ]; then
    aviso "E3. El sistema pide un reinicio pendiente de actualizaciones"
    info "     Mejor reiniciar AHORA que a mitad de la Fase 2."
else
    ok "E3. No hay reinicios pendientes"
fi

# =============================================================================
# BLOQUE F - EL SERVIDOR DHCP  (especifico de Academia 2)
# =============================================================================
echo "" | tee -a "$INFORME"
echo "--- F. Servidor ISC DHCP ---" | tee -a "$INFORME"

if systemctl is-active isc-dhcp-server >/dev/null 2>&1; then
    ok "F1. El servidor ISC DHCP esta activo"
else
    fallo "F1. El servidor ISC DHCP NO esta activo"
    info "     Sin el, los clientes no reciben IP automaticamente."
    info "     Revisa: sudo systemctl status isc-dhcp-server"
fi

if systemctl is-enabled isc-dhcp-server >/dev/null 2>&1; then
    ok "F2. Y arrancara solo en el proximo inicio"
else
    fallo "F2. El DHCP NO esta habilitado para el arranque"
    info "     Hoy funciona. El lunes, no. Y un lunes a las 8:30 es cuando"
    info "     encienden todos los equipos de la academia."
fi

# El DHCP tiene que escuchar SOLO en la interfaz correcta, no en todas.
# 0.0.0.0:67 significa que esta repartiendo IPs a cualquier red que pregunte,
# incluida la del instituto.
DHCP_LISTEN=$(ss -ulpn 2>/dev/null | grep ':67 ' | head -1)
if [ -n "$DHCP_LISTEN" ]; then
    if echo "$DHCP_LISTEN" | grep -qE "(0\.0\.0\.0|\*):67"; then
        fallo "F3. El DHCP escucha en TODAS las interfaces (0.0.0.0:67)"
        info "     Eso reparte direcciones tambien a la red del instituto."
        info "     Configuralo para escuchar solo en la interfaz del laboratorio."
    elif echo "$DHCP_LISTEN" | grep -q "172.20.10"; then
        ok "F3. El DHCP escucha en una interfaz de la red de la academia"
    else
        aviso "F3. El DHCP escucha, pero no en 172.20.10.x"
        info "     Comprueba que la interfaz es la correcta."
    fi
else
    aviso "F3. No se detecta nada escuchando en el puerto 67/UDP"
    info "     Puede ser un falso negativo si el ss necesita flags distintos."
    info "     Compruebalo tu: ss -ulpn | grep dhcp"
fi

# dhcpd.conf: el fichero de configuracion tiene que existir y tener la subred.
if [ -f /etc/dhcp/dhcpd.conf ]; then
    if grep -q "172.20.10.0" /etc/dhcp/dhcpd.conf 2>/dev/null; then
        ok "F4. dhcpd.conf declara la subred 172.20.10.0"
    else
        fallo "F4. dhcpd.conf NO contiene la subred 172.20.10.0"
        info "     Sin declaracion de subred, el DHCP no sabe que direcciones dar."
    fi

    # Las reservas por MAC para los dos clientes.
    RESERVA20=$(grep -c "172.20.10.20" /etc/dhcp/dhcpd.conf 2>/dev/null)
    RESERVA21=$(grep -c "172.20.10.21" /etc/dhcp/dhcpd.conf 2>/dev/null)
    if [ "${RESERVA20:-0}" -ge 1 ]; then
        ok "F5. Reserva para 172.20.10.20 (aula1-pc01) configurada"
    else
        fallo "F5. Falta la reserva para 172.20.10.20 (aula1-pc01)"
    fi
    if [ "${RESERVA21:-0}" -ge 1 ]; then
        ok "F6. Reserva para 172.20.10.21 (aula4-prof) configurada"
    else
        fallo "F6. Falta la reserva para 172.20.10.21 (aula4-prof)"
    fi

    # DDNS: tiene que estar habilitado y con la zona configurada.
    if grep -q "ddns-updates on" /etc/dhcp/dhcpd.conf 2>/dev/null || \
       grep -q "ddns-update-style standard" /etc/dhcp/dhcpd.conf 2>/dev/null; then
        ok "F7. El DDNS esta habilitado en dhcpd.conf"
    else
        fallo "F7. El DDNS NO esta habilitado en dhcpd.conf"
        info "     Sin DDNS, los clientes reciben IP pero el DNS no los registra."
        info "     Busca 'ddns-updates on' en el material de BoochanV1_DHCP."
    fi

    if grep -qi "zone.*academia.local" /etc/dhcp/dhcpd.conf 2>/dev/null; then
        ok "F8. La zona ACADEMIA.LOCAL esta declarada para el DDNS"
    else
        fallo "F8. Falta la declaracion de zona para el DDNS"
        info "     El DDNS necesita saber EN QUE ZONA del DNS escribir los registros."
    fi
else
    fallo "F4. No existe /etc/dhcp/dhcpd.conf"
    info "     El ISC DHCP no esta instalado o el fichero esta en otra ruta."
fi

# La clave TSIG: necesaria para que el DHCP y el DNS se fien el uno del otro.
if [ -f /etc/dhcp/ddns-keys/dhcp-tsig.key ] 2>/dev/null || \
   grep -q "secret" /etc/dhcp/dhcpd.conf 2>/dev/null; then
    ok "F9. La clave TSIG para el DDNS esta generada"
else
    aviso "F9. No se encuentra la clave TSIG"
    info "     Sin clave compartida, el DNS rechazara las actualizaciones del DHCP."
fi

# =============================================================================
# VEREDICTO
# =============================================================================
echo "" | tee -a "$INFORME"
echo "============================================================" | tee -a "$INFORME"
if [ "$FALLOS" -eq 0 ] && [ "$AVISOS" -eq 0 ]; then
    echo " VEREDICTO: Fase 1 SUPERADO" | tee -a "$INFORME"
elif [ "$FALLOS" -eq 0 ]; then
    echo " VEREDICTO: Fase 1 SUPERADO CON $AVISOS AVISO(S)" | tee -a "$INFORME"
    echo " Un aviso no es un fallo: es algo que TU tienes que justificar." | tee -a "$INFORME"
else
    echo " VEREDICTO: Fase 1 NO SUPERADO - $FALLOS FALLO(S)" | tee -a "$INFORME"
    echo " El arreglo no viene aqui. Es un proyecto, no una practica guiada." | tee -a "$INFORME"
fi
echo "============================================================" | tee -a "$INFORME"

{
  echo ""
  echo "ESTE SCRIPT NO HA COMPROBADO:"
  echo "  - Que la direccion sobreviva DE VERDAD a un reinicio (reinicia y miralo)"
  echo "  - Que se pueda entrar por SSH DESDE OTRA maquina"
  echo "  - Que las MAC de las reservas coincidan con las de los clientes reales"
  echo "  - Que el DDNS funcione de verdad (necesita el DNS de la Fase 2)"
  echo "  - Que exista la instantanea 'AC2 · Fase 1 terminada' ni la copia .ova"
  echo ""
  echo "Todo eso lo tienes que demostrar tu, en el video de verificacion."
} | tee -a "$INFORME"

if [ -n "$SUDO_USER" ]; then
    chown "$SUDO_USER":"$SUDO_USER" "$INFORME" 2>/dev/null
fi

echo ""
echo "Informe guardado en: $(pwd)/$INFORME"

[ "$FALLOS" -eq 0 ] && exit 0 || exit 1
