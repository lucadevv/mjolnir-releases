# mjolnir — releases

Repositorio de **distribución** de mjolnir. Acá viven **solo los binarios oficiales**, sus checksums y el instalador.

> **mjolnir es software propietario de código cerrado.** El código fuente no se publica ni se distribuye. Este repo contiene únicamente los ejecutables compilados y las notas de cada versión. El uso de los binarios se rige por el [EULA](EULA.md).

---

## Instalar

```bash
curl -fsSL https://raw.githubusercontent.com/lucadevv/mjolnir-releases/main/install.sh | bash
```

El instalador:

1. detecta tu plataforma (`darwin-arm64`, `darwin-x64`, `linux-x64`, `linux-arm64`);
2. baja el binario del último release **y** su `SHA256SUMS.txt`;
3. **verifica el checksum SHA-256** — si no coincide, no instala nada;
4. lo deja en `~/.local/bin/mjolnir` y lo prueba (`mjolnir --version`);
5. si encuentra el CLI `claude`, registra el servidor MCP (`claude mcp add -s user mjolnir -- mjolnir mcp`).

Variables opcionales:

| Variable | Efecto |
|---|---|
| `MJOLNIR_VERSION=v1.8.0` | instala ese tag en vez del último |
| `MJOLNIR_BIN_DIR=/otra/ruta` | cambia el directorio de instalación (default `~/.local/bin`) |
| `MJOLNIR_NO_MCP=1` | no registra el MCP en Claude Code |

Después:

```bash
mjolnir doctor                        # autodiagnóstico
mjolnir index /ruta/a/tu/proyecto     # construye el grafo de hechos
mjolnir verdict /ruta/a/tu/proyecto   # salud del proyecto
mjolnir update                        # actualizar (verifica checksum igual que el instalador)
```

Si `~/.local/bin` no está en tu `PATH`, el instalador te dice qué línea agregar a tu `~/.zshrc` o `~/.bashrc`.

---

## Instalación manual (sin script)

```bash
TAG=v1.8.0                      # o el tag que quieras
PLATFORM=darwin-arm64           # darwin-arm64 | darwin-x64 | linux-x64 | linux-arm64
BASE="https://github.com/lucadevv/mjolnir-releases/releases/download/$TAG"

curl -fL "$BASE/mjolnir-$PLATFORM" -o mjolnir
curl -fL "$BASE/SHA256SUMS.txt" -o SHA256SUMS.txt

# verificá ANTES de ejecutar (macOS: shasum -a 256 · Linux: sha256sum)
shasum -a 256 mjolnir
grep "mjolnir-$PLATFORM" SHA256SUMS.txt

chmod +x mjolnir && mv mjolnir ~/.local/bin/mjolnir
```

**Verificar el checksum no es opcional.** Si el hash que calculás no es idéntico al de `SHA256SUMS.txt`, ese archivo no es el binario que publicamos: borralo y no lo ejecutes.

---

## Qué es mjolnir

Una herramienta de análisis estático que extrae el **grafo de hechos** de un codebase — puntos de entrada, seams HTTP/eventos, journeys de UI a base de datos, dead-ends — y los sirve con evidencia `file:line`, tanto por CLI como por un servidor **MCP** para agentes de código (Claude Code, Cursor y cualquier cliente MCP).

**El análisis corre 100% local.** Por defecto tu código no sale de tu máquina: no se sube, no se manda a ningún servidor. Las cosas que tocan la red son cuatro, y ninguna es el análisis:

1. **bajar el binario** (el instalador y `mjolnir update`);
2. **la telemetría de blindspots** — opt-in, apagada por defecto: métricas agregadas y anónimas, jamás código ni nombres de archivos (`mjolnir blindspots --show-payload` te imprime el envío exacto antes de enviarlo);
3. **renovar la licencia**, y solo si tenés una **suscripción**: un check-in periódico y no bloqueante que se puede apagar (ver [Planes y precios](#planes-y-precios)). Una licencia **perpetua** no toca la red nunca;
4. **los embeddings del tier semántico** — apagados por defecto; si los prendés (`mjolnir config embeddings`), el texto de los símbolos sale hacia **el endpoint que vos elijas**: apuntalo a un Ollama tuyo y no sale de tu máquina.

Lenguajes con extractor: TypeScript/JavaScript (+ Vue, Svelte, Astro), Python, Go, Java, Kotlin, Swift y Dart. La cobertura no es pareja entre lenguajes.

---

## Plataformas

| Asset | Sistema |
|---|---|
| `mjolnir-darwin-arm64` | macOS Apple Silicon |
| `mjolnir-darwin-x64` | macOS Intel |
| `mjolnir-linux-x64` | Linux x86-64 |
| `mjolnir-linux-arm64` | Linux ARM64 |
| `SHA256SUMS.txt` | checksums SHA-256 de los cuatro |

Windows no está soportado (funciona bajo WSL2 con los binarios de Linux, sin garantía).

---

## Planes y precios

| Plan | Precio | Qué desbloquea |
|---|---|---|
| **FREE** | gratis, para siempre | El core estático completo sobre **1 proyecto registrado**: `index` · `overview` · `verdict` · `next` · `history` · `flow` · `journeys` · `seams` · `findings` · `traces` · `similar` (estructural) · `doctor` · `serve` (API + dashboard web) · `mjolnir mcp` |
| **PRO** | US$ 19 por mes · o US$ 190 al año | Proyectos ilimitados + `arch` · `specs` · `coverage` · `blindspots` · `changes` · `crossref` · `clones` · `similar --semantic` · `watch` (el grafo en vivo) |
| **TEAM** | US$ 39 por asiento, por mes · o US$ 390 al año | Todo lo de PRO + `town` (el board A2A multi-agente) |

El tier FREE no necesita key, ni cuenta, ni tarjeta: instalás y funciona.

**Cómo conseguir una key, hoy:** el checkout todavía no está habilitado — no hay página de pago, y no te vamos a inventar un link. Escribí a **contact@luiscarranza.com** con el plan y la cantidad de asientos que querés, y te llega la key por mail. Cuando el checkout esté online, va a estar acá.

<!-- PENDIENTE-CHECKOUT-README — cuando exista la URL de pago (los botones de la landing llevan los
     marcadores PENDIENTE-CHECKOUT-PRO / PENDIENTE-CHECKOUT-TEAM), reemplazar el párrafo de arriba por
     los links de compra. Hasta que exista, NO se publica ninguna URL de checkout. -->

```bash
mjolnir license activate <key>   # activa (la key llega por mail: es una sola línea larga)
mjolnir license status           # plan, modelo (perpetua/suscripción) y qué se envía en el check-in
```

### Activación y check-in — qué toca la red y qué no

- **Activar es offline, siempre.** `mjolnir license activate <key>` verifica la firma Ed25519 contra las claves públicas embebidas en el binario. No consulta a ningún servidor, ni con perpetua ni con suscripción.
- **Licencia perpetua: cero red, jamás.** Ni al activar, ni después. El fingerprint de máquina existe pero nunca se transmite.
- **Suscripción: se renueva sola con un check-in.** No es un demonio corriendo de fondo: es un techo de como mucho una vez cada ~24 h (con jitter) que se consulta cuando pasa alguno de estos tres momentos — arranca el servidor MCP en tu editor, corrés `mjolnir update`, o lo forzás vos con `mjolnir license refresh`. Es **no bloqueante**: timeout corto, y si el server no contesta seguís trabajando con tu key local sin que nada se corte.
- **Qué viaja en ese check-in:** exactamente `{key, fingerprint, version}`. El `fingerprint` es un hash local de tu máquina y es lo que permite contar los asientos de tu plan. Nunca viaja código, ni rutas, ni nombres de archivos.
- **Se apaga:** `mjolnir license checkin off` (o `MJOLNIR_LICENSE_CHECKIN=0`) apaga el check-in entero — ahí renovás pegando la key nueva a mano. `MJOLNIR_LICENSE_FINGERPRINT=0` deja el check-in prendido pero sin el fingerprint.
- **Se puede auditar antes de que pase:** `mjolnir license status` imprime el endpoint y el body literal que se enviaría.

---

## Licencia y uso

- El binario incluye un tier **FREE** que funciona completo, sin key, para un proyecto.
- Los planes pagos se **activan offline**: `mjolnir license activate <key>` (verificación local por firma). Una licencia perpetua no toca la red nunca; una suscripción se renueva con un check-in periódico, no bloqueante y opt-out — el detalle exacto está en [Planes y precios](#planes-y-precios) y en el [EULA](EULA.md), cláusula 5.
- El uso de los binarios está sujeto al **[EULA](EULA.md)**. Instalarlo o usarlo implica aceptarlo.
- Prohibido redistribuir los binarios, hacerles ingeniería inversa u ofrecerlos como servicio a terceros (ver EULA, cláusula 3).

© Luis Carranza, LLC. Todos los derechos reservados.
