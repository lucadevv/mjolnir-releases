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

**El análisis corre 100% local.** El código analizado nunca sale de tu máquina: no se sube, no se manda a ningún servidor. Las únicas conexiones de red son la descarga del binario y, si la habilitás explícitamente, la telemetría opt-in (métricas agregadas y anónimas, jamás código ni nombres de archivos).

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

## Licencia y uso

- El binario incluye un tier **FREE** que funciona completo, sin key, para un proyecto.
- Los planes pagos se activan **offline**: `mjolnir license activate <key>` (verificación local por firma, cero red).
- El uso de los binarios está sujeto al **[EULA](EULA.md)**. Instalarlo o usarlo implica aceptarlo.
- Prohibido redistribuir los binarios, hacerles ingeniería inversa u ofrecerlos como servicio a terceros (ver EULA, cláusula 3).

© Luis Carranza, LLC. Todos los derechos reservados.
