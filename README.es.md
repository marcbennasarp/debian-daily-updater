# Actualizaciones diarias de APT para Debian

Esta carpeta instala un temporizador de systemd que ejecuta `apt-get update` y `apt-get upgrade --with-new-pkgs -y` cada día a las **04:00 según la zona horaria del sistema**. Funciona con independencia de las aplicaciones alojadas en el equipo.

## Requisitos

- Debian con systemd y APT.
- Acceso como root para instalar, cambiar la hora o desinstalar el servicio.

Los scripts se ejecutan sin interacción, conservan los archivos de configuración existentes cuando dpkg pregunta y permiten instalar dependencias nuevas. No cambian de versión mayor de Debian, eliminan paquetes ni reinician el equipo automáticamente. Una actualización de paquetes puede reiniciar servicios; revisa el registro y programa un reinicio aparte cuando sea necesario.

## Instalar

Revisa los scripts, copia esta carpeta al equipo Debian y ejecuta como root:

```sh
/ruta/a/debian-daily-apt-updates/install.sh
```

El instalador guarda el estado previo de `apt-daily.timer` y `apt-daily-upgrade.timer`, instala el temporizador nuevo y desactiva los anteriores si estaban activos para evitar ejecuciones simultáneas de APT. La primera ejecución automática será a las próximas 04:00; instalarlo no inicia una actualización.

## Cambiar la hora

Ejecuta como root, con formato de 24 horas y hora local:

```sh
/ruta/a/debian-daily-apt-updates/change-time.sh 05:30
```

La nueva programación entra en vigor inmediatamente. El script cambia el temporizador, sin iniciar una actualización. Consulta la zona horaria con `timedatectl show -p Timezone`.

## Comprobar el estado

```sh
systemctl list-timers --all debian-daily-apt-upgrade.timer
journalctl -u debian-daily-apt-upgrade.service -n 100 --no-pager
test -e /run/reboot-required && echo 'Reinicio necesario'
```

## Desinstalar

Ejecuta como root:

```sh
/ruta/a/debian-daily-apt-updates/uninstall.sh
```

El desinstalador se niega a interrumpir una actualización en curso. Elimina el temporizador y el servicio propios y restaura el estado anterior de los temporizadores de APT de Debian.
