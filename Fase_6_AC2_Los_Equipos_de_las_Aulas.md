## Fase 6 · Los equipos de las aulas

> **[Módulo: SOR — Sistemas Operativos en Red]** · **Proyecto Final del Bloque 2 · Boochan Academy (ISC DHCP)**
> 🧭 Índice del proyecto: [[02_Indice_Proyecto]] · 🏫 El cliente: [[00_El_Cliente_Boochan_Academy]]
>
> **📦 Entrega:** tres vídeos · instantáneas `AC2 · Fase 6 terminada` de las **tres** máquinas · copias `.ova`

---

> [!important] ✍️ Este apartado son TRES vídeos y lo que produzcas va a tu repositorio
> | | |
> | :--- | :--- |
> | 📹 **3 vídeos** | `B2 · AC2 · F6 · Implementación` / `· Verificación` / `· Averías`, en la playlist `B2_Academia_2` |
> | 📝 **1 entrada de apuntes** | `b2-ac2.6-los-equipos-de-las-aulas.md` en `00_Apuntes/Trimestre_N/B2_Ubuntu_Local/`, con la estructura del **Bloque 0 · Fase 0.1.b** |
> | 💿 **Copias `.ova`** | A tu **disco externo**. Nunca a GitHub |
>
> **Identifícate al empezar cada vídeo** y pon **timestamps** en la descripción (`00:00 Presentación` y uno por paso). Los dos son corte duro en la rúbrica. Si algo de esto no lo tienes montado: **[[01_ANTES_DE_EMPEZAR]]**.

## **1 · EL ENCARGO**

> [!quote] 🗣️ Lo que te dice el cliente
> *"Esto es lo que quiero ver funcionando. Coge un ordenador del aula 1 y otro del aula 4, que están en plantas distintas, y enséñame que un chaval entra en los dos con su usuario y encuentra lo suyo. Y de paso me enseñas lo otro: que desde el ordenador del alumno no se vean los exámenes, y que desde el del profesor sí. Si eso funciona, para mí el trabajo está hecho."*

> [!info] 🎯 Lo que ha pedido de verdad, traducido
> El cliente acaba de definirte **la prueba de aceptación** del proyecto. Es lo que va a mirar antes de pagarte.
> - **Un equipo de aula** y **un equipo de profesor**, unidos al dominio.
> - **La misma persona entrando en los dos**, con sus cosas.
> - **La matriz de la Fase 5, demostrada desde el sitio donde se nota**: el listado de red de un Windows.

> [!danger] 🛑 Qué significa "encontrar lo suyo", y qué NO
> Se cumple con **dos** cosas y solo con esas dos:
> 1. Que **sus credenciales valgan en cualquier equipo**.
> 2. Que **su carpeta personal viva en el servidor** y le llegue por red desde donde se siente.
>
> **Los perfiles móviles quedan fuera de este proyecto.** El escritorio, el fondo de pantalla y los iconos **no** tienen que viajar con el alumno: eso es otra tecnología, con otros problemas.
>
> Si te pones a montarlos, estás haciendo trabajo que nadie te ha pedido, que **no se corrige** y que te va a dar quebraderos de cabeza gratis. **El cliente quiere sus ficheros, no su fondo de pantalla.**

> [!info] 🔴 Hoy la red la pone el DHCP, no tú
> En la **Fase 1** dejaste configuradas dos reservas por MAC en `dhcpd.conf`: `172.20.10.20` para `aula1-pc01` y `172.20.10.21` para `aula4-prof`. También configuraste el DDNS para que, cuando el DHCP les asigne la IP, el DNS del dominio registre automáticamente sus nombres.
>
> **Hoy no configuras IPs.** Hoy compruebas que la infraestructura que montaste entonces funciona cuando los clientes encienden por primera vez. Esa es la diferencia con la Academia 1: allí ponías la IP a mano en cada Windows; aquí **el servidor ya sabe qué IP le toca a cada MAC**, y tienes que demostrar que se la da.

---

## **2 · IMPLEMENTACIÓN**

> [!example] 🎬 Antes de empezar
> 1. Léete el apartado entero.
> 2. Recupera **las cuatro pruebas que dejaste pendientes en la Fase 5**. Hoy se tachan.
> 3. Comprueba que el servidor está arrancado, que el dominio responde y que **el servicio DHCP está activo** antes de encender ningún cliente. Media hora de diagnóstico en Windows por un servidor apagado es un clásico.
> 4. **Arranca la grabación e identifícate.**

**Lo que tiene que existir al final de este apartado:**

- [ ] **Dos máquinas virtuales con Windows 11 instalado por ti**, desde la ISO:
  - `aula1-pc01` → `172.20.10.20` por reserva DHCP, hará de **equipo de alumno** (planta baja)
  - `aula4-prof` → `172.20.10.21` por reserva DHCP, hará de **equipo de profesor** (primera planta)
- [ ] Las dos **reciben su IP del servidor DHCP**, sin que tú hayas tocado la configuración de red.
- [ ] Las dos **unidas al dominio** `ACADEMIA.LOCAL`.
- [ ] Se puede iniciar sesión en las dos **con cuentas del dominio**.
- [ ] Un alumno, al iniciar sesión, **llega a su carpeta personal** — y es la misma en los dos equipos.
- [ ] El profesorado llega a lo suyo: `material`, `examenes` y las carpetas del alumnado.
- [ ] **La matriz de la Fase 5 se cumple y se demuestra**, cliente a cliente.

> [!info] 💿 Sí, las instalas tú. Y no te voy a explicar cómo
> **Instalar Windows 11 en una máquina virtual lo hiciste el curso pasado.** No es contenido de este módulo y aquí no se repite: tienes la ISO en un pendrive desde el Bloque 0 y sabes crear una VM.
>
> Solo cuatro cosas que **sí** son de este apartado, porque si las fallas te bloquean después:
>
> | | |
> | :--- | :--- |
> | **El nombre del equipo** | Ponlo **durante la instalación** o justo después. Tiene que coincidir **exactamente** con el que pusiste en la reserva DHCP: `aula1-pc01` y `aula4-prof`. Si no coincide, el DDNS registrará un nombre distinto y las referencias por DNS fallarán |
> | **Cuenta local, no de Microsoft** | Una cuenta Microsoft en un equipo que va a un dominio es un lío innecesario. **Cuenta local, sin conectar a internet** durante la instalación |
> | **La tarjeta de red** | Del mismo tipo que le pusiste al servidor en la Fase 1. Si no se ven, no hay dominio que valga. **Y la MAC de esta tarjeta tiene que ser la que pusiste en `dhcpd.conf`** — compruébala antes de arrancar el cliente por primera vez |
> | **Instantánea antes de unir** | Con Windows recién instalado, actualizado y **antes de tocar el dominio**. Es tu punto de retorno |
>
> **La segunda máquina no la instales dos veces.** Piensa: tienes una VM de Windows limpia y con instantánea, y necesitas otra igual con distinto nombre y distinta IP. Ya sabes hacer esto — y ya sabes cuál es la trampa de hacerlo mal *(la Fase 6 te va a cobrar en el dominio)*.

> [!danger] 🛑 El orden de hoy es distinto al de Academia 1, y hay un motivo
> En la Academia 1 entrabas a Windows, ponías la IP fija a mano y luego comprobabas que veía al servidor. **Aquí no pones IP: enciendes y el DHCP se la da.**
>
> Pero para que el DHCP funcione, el cliente tiene que estar configurado para pedir IP por DHCP — que en Windows es la opción por defecto. **No tienes que configurar nada de red en el cliente.** Lo que tienes que hacer es **comprobar que la ha recibido bien**:
>
> ```
> ipconfig /all
> ```
>
> Ahí tiene que salir `172.20.10.20` (o `.21`), con el servidor DHCP apuntando a `172.20.10.5`, y el sufijo DNS `academia.local`.

> [!warning] ⚠️ Tres cosas que tiene que tener un cliente para unirse a un dominio, y solo una es obvia
> Si la unión falla, el 95 % de las veces es una de estas:
> - **A quién le pregunta el nombre.** Un cliente que resuelve nombres por internet **no encuentra el dominio**, aunque el servidor esté a un metro. En tu caso el DHCP le ha dado también la dirección del servidor DNS — comprueba que es `172.20.10.5`.
> - **La hora.** La autenticación del dominio **rechaza cualquier cosa con más de cinco minutos de desfase**. Y una máquina virtual que ha estado pausada tiene el reloj parado en el día que la pausaste.
> - **La red.** Que las dos máquinas estén en el mismo sitio y se vean.
>
> Los tres los sufriste en el **Bloque 2 · Fase 8**. **Compruébalos antes de intentar la unión**, no después de tres intentos fallidos.

> [!danger] 🛑 Si la Fase 2 quedó mal, hoy te enteras
> Aquí es donde aparece *"no se encuentra el dominio"* si el servicio se anunció por la tarjeta equivocada. **No es un problema de Windows.** Si te pasa, el diagnóstico empieza en el servidor.
>
> Y esa es la lección: **el apartado donde se manifiesta un fallo casi nunca es el apartado que lo causó.**

> [!warning] 🟠 El fallo nuevo de hoy: la MAC que no coincide
> En la Fase 1 escribiste dos MAC en `dhcpd.conf`. Esas MAC tienen que ser **exactamente** las de las tarjetas de red de tus dos Windows virtuales.
>
> Si creaste la VM y la MAC es otra, el DHCP le dará una IP cualquiera del rango dinámico — no la `.20` ni la `.21`. Y el DDNS no registrará `aula1-pc01.academia.local`, sino un nombre que ni conoces.
>
> **Comprueba la MAC de cada VM ANTES de arrancarla por primera vez**, en la configuración de VirtualBox. Si no coincide con la del `dhcpd.conf`, tienes dos caminos:
> - **Cambiar la MAC en VirtualBox** para que coincida con la reserva.
> - **Actualizar `dhcpd.conf`** con la MAC real de la VM y reiniciar el servicio DHCP.
>
> El segundo camino es más realista —en una academia de verdad las MAC vienen de fábrica y no las eliges— pero obliga a reconfigurar el servidor. **Elige uno, hazlo y explica en el vídeo por qué elegiste ese.**

> [!question] 🤔 Para decir en voz alta en el vídeo
> 1. Al unir el equipo al dominio te pide credenciales. **¿De quién, y por qué de esa cuenta y no de un profesor?**
> 2. Después de unir, Windows obliga a reiniciar. **¿Por qué? ¿Qué no se aplica hasta ese reinicio?**
> 3. La carpeta personal del alumno se conecta como unidad de red. **¿Qué pasa si no la marcas como persistente?** ¿Y qué pasaría con 120 alumnos si tuvieras que conectarla a mano en cada equipo?
> 4. La pregunta buena: **¿por qué usas el nombre del servidor y no su dirección** cuando conectas la carpeta? *(Pista: tiene que ver con cómo se demuestra tu identidad, y con que una de las dos formas es más antigua y menos segura.)*
> 5. 🔴 **El cliente recibe la IP `.20` sin que tú hayas tocado nada.** ¿Qué piezas de la Fase 1 están trabajando para que eso ocurra? Nómbralas todas.
> 6. 🔴 **¿Cómo sabe el servidor DHCP a qué MAC darle qué IP?** ¿Y qué pasaría si dos tarjetas tuvieran la misma MAC en esta red?
> 7. 🔴 Cuando haces `ping aula1-pc01` desde el servidor, responde `172.20.10.20`. **¿Quién ha metido ese registro en el DNS?** No has sido tú — ¿quién y cuándo?

---

## **3 · VERIFICACIÓN**

> [!danger] 🛑 Hoy la verificación ES el encargo
> En los apartados anteriores comprobabas tu trabajo. **Hoy demuestras lo que el cliente compró.** Este vídeo es el que le enseñarías a él.

**Las nueve pruebas del punto 8 de [[00_El_Cliente_Boochan_Academy]], una por una.** No te las voy a repetir aquí: están escritas, tienes que ir a buscarlas, y **eres tú quien decide con qué cuentas y desde qué equipo demuestras cada una.**

| Lo que se corrige de esta parte | Qué significa |
| :--- | :--- |
| **Que estén las nueve** | Ninguna se da por hecha porque "es evidente" |
| **Que uses el equipo adecuado** | Hay pruebas que solo tienen sentido desde el equipo de alumno, y otras desde el de profesor |
| **Que se vea el resultado, no solo el intento** | Un mensaje de error es un resultado. Léelo en voz alta |
| **Que interpretes** | *"Ha salido esto, y significa que se cumple la regla tal"* |

> [!warning] ⚠️ La prueba 1 es la del cliente, y necesita las DOS máquinas
> *"Un alumno entra en `aula1` y luego en `aula4` y encuentra sus cosas."*
>
> Para hacerla de verdad tienes que iniciar sesión con **el mismo alumno en los dos equipos**. Y para que sirva de algo: **deja un fichero desde uno y ábrelo desde el otro.** Eso es la demostración; entrar y salir no lo es.
>
> El equipo `aula4-prof` es "de profesor" por su papel en la academia, **no porque tenga nada que se lo impida**: es un Windows del dominio y un alumno también puede iniciar sesión ahí. Justo por eso vale como segunda aula.

> [!danger] 🛑 Las pruebas de invisibilidad son las que no pudiste hacer en la Fase 5
> `examenes` para un alumno y `secretaria` para un profesor **no pueden aparecer en el listado de red**. Ni aparecer.
>
> **Enseña el listado completo en pantalla**, no solo el intento de abrir. La diferencia entre *"no puedo entrar"* y *"ni siquiera está"* es todo el requisito 3E del cliente, y solo se ve así.

> [!info] 🔴 Y hoy además: las pruebas de red que en la Academia 1 no existían
> Además de las nueve del cliente, hoy tienes que demostrar que **el DHCP y el DDNS funcionan con los clientes de verdad**:
>
> | # | Tiene que quedar demostrado | Desde dónde |
> | :--- | :--- | :--- |
> | 🔴 10 | Cada cliente recibe **exactamente** la IP de su reserva | `ipconfig /all` en cada Windows |
> | 🔴 11 | El servidor DHCP es `172.20.10.5` y el sufijo DNS es `academia.local` | `ipconfig /all` en cada Windows |
> | 🔴 12 | `aula1-pc01.academia.local` resuelve a `172.20.10.20` | `nslookup` desde el servidor |
> | 🔴 13 | `aula4-prof.academia.local` resuelve a `172.20.10.21` | `nslookup` desde el servidor |
> | 🔴 14 | Los recursos compartidos son accesibles por nombre DNS, no por IP | `\\srv-academia.academia.local\material` desde un cliente |

> [!example] 🤖 Y el verificador, en el servidor
> ```bash
> sudo ./verificar_ac2_proyecto.sh
> ```
> Del bloque `A` al `G`, todo en verde. **Pero fíjate en lo que dice el final del informe**: hay cosas que el script declara que no puede comprobar. Esas son exactamente las que acabas de demostrar tú desde Windows.
>
> 🔴 El bloque `G` incluye ahora comprobaciones de DHCP y DDNS que no estaban en la Academia 1. Si algo sale en rojo, vuelve a la Fase 1.

> [!important] ✍️ Anota lo que el verificador no puede comprobar y tú sí has demostrado hoy
> Igual que en la Fase 5 dejaste cuatro pruebas pendientes que hoy has tachado. **Un script no sustituye a una prueba real. Complementa.**

---

## **4 · LABORATORIO DE AVERÍAS**

> [!danger] 🛑 Requisito: instantánea de las TRES máquinas
> Hoy hay tres VM en juego. Si rompes un cliente y no tienes punto de retorno **de ese cliente**, te toca reinstalar Windows.

---

### **AVERÍA 1 · El reloj**

> [!bug] 🔨 Qué tienes que romper
> En el **equipo de aula**, para el servicio que mantiene la hora en su sitio y **adelanta el reloj diez minutos**.
>
> Luego cierra sesión e intenta entrar con una cuenta del dominio.

> [!question] 🤔 Predice antes de ejecutar
> 1. ¿Seguirá el equipo viendo al servidor? ¿Y resolviendo su nombre?
> 2. ¿Qué mensaje crees que dará al intentar iniciar sesión?
> 3. **¿Va a mencionar la hora ese mensaje?**

**Lo que tienes que hacer tú:** diagnosticarlo desde el síntoma. Y **copiar el mensaje de error tal cual**, porque la gracia de esta avería está ahí: en lo poco que se parece el mensaje a la causa.

> [!success] 🎯 Lo que se te evalúa aquí
> Que sepas que **la autenticación de un dominio depende de la hora**, y que un desfase de minutos tira abajo un sistema que por lo demás está perfecto.
>
> Y el caso real que te vas a encontrar: **una máquina virtual que estuvo pausada tres semanas**. Al reanudarla, su reloj cree que sigue siendo el día que la pausaste. Si un lunes nadie puede entrar y el viernes iba todo bien, esto es lo primero que se mira.

---

### **AVERÍA 2 · La carpeta que reaparece**

> [!bug] 🔨 Qué tienes que romper
> En el **servidor**, quita la opción que hace que un recurso publicado **no aparezca** en el listado de red de quien no tiene acceso. Quítala solo de `examenes`.
>
> Haz copia del fichero antes, **valida antes de aplicar** y aplica el cambio.

> [!question] 🤔 Predice antes de ejecutar
> 1. Después de esto, ¿podrá un alumno **entrar** en `examenes`?
> 2. ¿Podrá **verla**?
> 3. **¿Habrá algún comando en el servidor que te diga que algo va mal?**

**Lo que tienes que hacer tú:** comprobarlo **desde el equipo de aula**, con un alumno, mirando el listado de red. Y en el servidor, buscar qué comprobación lo detecta —hay una— y cuáles no lo detectan, que son casi todas.

> [!danger] 🤯 Fíjate en lo que NO ha pasado
> **Nada.** El acceso sigue perfectamente denegado: el alumno no puede abrir la carpeta. Los permisos son correctos, la lista de accesos es correcta, el servicio funciona.
>
> Lo único que has roto es que ahora **el alumno sabe que la carpeta existe**. Y eso, desde el servidor, **no se puede comprobar por ningún medio**.

> [!success] 🎯 Lo que se te evalúa aquí
> Que **denegar el acceso y ocultar la existencia son dos capas distintas**, y que la segunda importa más de lo que parece: los nombres de las carpetas son información.
>
> Y una idea que te vas a encontrar toda tu vida profesional: **hay configuraciones que no se pueden verificar desde donde se escriben.** Por eso la Fase 5 te dejó cuatro pruebas anotadas en vez de fingir que estaba todo comprobado.

---

### **AVERÍA 3 · La reserva que no llega**

> [!bug] 🔨 Qué tienes que romper
> En el **servidor**, edita `dhcpd.conf` y **cambia la MAC** de la reserva de `aula1-pc01` por una que no existe en tu red. Una MAC cualquiera distinta.
>
> Valida el fichero, reinicia el servicio DHCP y **reinicia el equipo `aula1-pc01`** para que pida IP otra vez.

> [!question] 🤔 Predice antes de ejecutar
> 1. ¿Recibirá el cliente alguna IP, o se quedará sin nada?
> 2. Si recibe una, **¿cuál será?**
> 3. ¿Qué pasará con el registro DNS de `aula1-pc01.academia.local`?
> 4. ¿Notará algo el alumno al iniciar sesión?

**Lo que tienes que hacer tú:** diagnosticar qué IP ha recibido el cliente con `ipconfig /all`, compararla con lo que debería haber recibido, y rastrear en el servidor **qué ha pasado con el registro DNS**. Luego repara la MAC, reinicia el cliente y comprueba que vuelve a recibir la `.20`.

> [!success] 🎯 Lo que se te evalúa aquí
> Que entiendas lo que separa una reserva DHCP de una IP fija puesta a mano:
>
> | IP fija | Reserva DHCP |
> | :--- | :--- |
> | La pones tú en el cliente | La da el servidor cuando el cliente pregunta |
> | Si cambias la MAC del cliente, la IP sigue puesta | Si cambias la MAC, la reserva **no aplica** |
> | El DNS no se entera solo | El DDNS registra el nombre automáticamente — pero **solo si la reserva casa** |
>
> Y la consecuencia real: **si un día cambias la tarjeta de red de un equipo de aula, no recibirá su IP de siempre.** No es un fallo del DHCP: es la reserva que ya no le corresponde.

---

## **5 · PUNTO DE CONTROL**

> [!warning] ⚠️ Hoy son tres máquinas, y el orden importa
> **Apaga primero los clientes y el servidor al final.** Un cliente apagado a lo bruto mientras tiene la carpeta de red conectada puede dejar ficheros a medias.

Instantáneas: **`AC2 · Fase 6 terminada`** en las tres VM, todas apagadas de verdad.

```
SOR/Bloque_2/Proyecto_Academia/Fase 6/
    ├── B2-AC2-F6-servidor.ova
    ├── B2-AC2-F6-aula1-pc01.ova
    └── B2-AC2-F6-aula4-prof.ova
```

> [!question] 🔮 ¿Y si el disco externo se te queda corto?
> Va a pasar: seis copias del servidor más dos Windows ocupan mucho. **No borres a lo loco.**
>
> La regla que se defiende: conserva siempre **la Fase 2** *(el dominio, que es lo que no se reconstruye copiando comandos)*, **la Fase 5** *(la política entera)* y **la última**. Lo demás es negociable.
>
> **Decidir qué copia se borra es trabajo de administrador.** Di en el vídeo con qué criterio has decidido tú.

### ✅ Antes de pasar a la Fase 7

- [ ] Los tres vídeos subidos, **con identificación**.
- [ ] Las **nueve pruebas** del cliente demostradas, cada una desde el equipo que le corresponde.
- [ ] 🔴 Las **cuatro pruebas pendientes de la Fase 5**, tachadas.
- [ ] 🔴 Las **cinco pruebas de DHCP y DDNS**, completas.
- [ ] La prueba de movilidad hecha **con fichero de por medio**, no solo iniciando sesión.
- [ ] Verificador del `A` al `G` en verde.
- [ ] Instantáneas y `.ova` de **las tres máquinas**.

---

> [!summary] 🎓 Qué has demostrado en este apartado
> Que sabes integrar clientes en un dominio y —lo que de verdad importa— **demostrarle al cliente que tiene lo que pidió**, con una prueba por regla y desde el sitio donde se nota.
>
> Que la autenticación de un dominio **depende de la hora**, y que un desfase tumba un sistema perfecto sin decirte por qué.
>
> Y que **hay cosas que solo se ven desde el cliente**. Tu servidor puede estar impecable y la protección estar a medias.
>
> 🔴 Y la lección nueva de hoy: que **la IP de un cliente no la pones tú, la da el servidor** — siempre que la MAC coincida con lo que escribiste en la Fase 1. Si no, el DHCP sigue funcionando perfectamente... para otro.
>
> **Siguiente:** [[Fase_7_AC2_La_Entrega]] — funciona. Ahora hay que cerrarlo y entregarlo.
