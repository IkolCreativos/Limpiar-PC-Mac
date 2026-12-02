---
name: mac-wifi-airdrop
description: Diagnostica caídas o intermitencia del Wi-Fi de un Mac al usar AirDrop o Compartir internet, y bloqueos del chip Wi-Fi (BCMWLAN Chip Trap, watchdog). Úsala cuando el Wi-Fi se desconecte al recibir por AirDrop, no reconecte o falle el hotspot del iPhone.
---

# Wi-Fi que se cae con AirDrop o Compartir internet

Solo observa. Cualquier reinicio de ajustes o NVRAM lo hace la persona.

## 1. Diagnóstico

    bash scripts/diagnosticar_wifi.sh 30     # minutos hacia atrás

Pedir la hora exacta del fallo, qué equipo pierde la red, si los demás siguen
con internet y si el envío a otro receptor funciona.

## 2. Interpretar

| Hallazgo | Lectura |
|---|---|
| `BCMWLAN Chip Trap` / `will watchdog due to` | El chip o su firmware se bloquea y se reinicia |
| `AirDrop connection failed` (NWError 60 o 50) tras el bloqueo | Consecuencia de la caída |
| Señal buena (LQM) antes y después, otros equipos bien | Router poco probable |
| Sin bloqueos y sin `linkState:DOWN` | Revisar ajustes de red, interferencia y router |

## 3. Descartar en orden

1. Apagar, desconectar la corriente 30 s y encender.
2. Reiniciar NVRAM (Mac Intel): Option + Command + P + R unos 20 s.
3. Actualizar el iPhone y probar AirDrop una sola vez; revisar logs.
4. Arrancar un macOS limpio desde disco externo. Si también se bloquea, apunta a
   hardware; si no, a la instalación.
5. Servicio técnico con las capturas. Apple Diagnostics puede salir limpio.

Mientras tanto: cable USB, iCloud Drive o LocalSend en lugar de AirDrop, y
compartir internet del iPhone por USB.

## Trampas

- En zsh `log` es un comando interno: usar siempre `/usr/bin/log`. Si se
  silencian los errores, parece que no hay registros.
- `log show` de muchas horas tarda demasiado: acotar con `--start`/`--end`.
- Las capturas están en `/Library/Logs/CrashReporter/CoreCapture/WiFi`; su
  cantidad puede no reflejar todo el historial.
- No publicar logs sin revisar: contienen nombres de redes y equipos.

## Caso registrado (diciembre 2026)

iMac19,1, macOS 15.8.3, chip BCM4364. Al enviar por AirDrop del iPhone al iMac:
33 bloqueos entre 09:58:22 y 10:00:29, siempre
`BCMWLAN Chip Trap~Type=4,PC=0x1A9D85,LR=0x1D0737`. El envío a un MacBook
funcionaba y los demás equipos seguían con red. Hubo más
bloqueos del mismo tipo después (49 en total en una consulta posterior; el
último a las 10:56:33). **Causa sin determinar**
(firmware/driver o hardware): pendientes los pasos 1 a 5.
