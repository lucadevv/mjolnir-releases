#!/usr/bin/env bash
# MJOLNIR — instalador PÚBLICO de una línea.
#
#   curl -fsSL https://raw.githubusercontent.com/lucadevv/mjolnir-releases/main/install.sh | bash
#
# Baja el binario prebuilt desde el repo PÚBLICO de distribución (lucadevv/mjolnir-releases),
# VERIFICA el checksum contra SHA256SUMS.txt del MISMO release, y lo instala en ~/.local/bin.
# No necesita `gh`, ni cuenta de GitHub, ni acceso al repo de código (que es cerrado).
#
# Este archivo se regenera en cada release desde su fuente canónica: cualquier edición hecha
# directamente en el repo de distribución se pierde en la próxima publicación.
#
# Variables de entorno:
#   MJOLNIR_VERSION=v1.8.0   → instala ese tag en vez del último
#   MJOLNIR_BIN_DIR=/ruta    → directorio de instalación (default ~/.local/bin)
#   MJOLNIR_NO_MCP=1         → no registra el MCP en Claude Code
set -euo pipefail

REPO="${MJOLNIR_RELEASES_REPO:-lucadevv/mjolnir-releases}"
BIN_DIR="${MJOLNIR_BIN_DIR:-${HOME}/.local/bin}"
BIN_PATH="${BIN_DIR}/mjolnir"
VERSION="${MJOLNIR_VERSION:-${1:-latest}}"

echo "== MJOLNIR install =="

# ── 0) herramientas mínimas ─────────────────────────────────────────────────────
command -v curl >/dev/null 2>&1 || { echo "✗ falta curl"; exit 1; }

# sha256: shasum -a 256 (macOS) o sha256sum (Linux). Sin ninguno NO instalamos:
# un binario sin verificar es exactamente lo que este instalador existe para evitar.
if command -v shasum >/dev/null 2>&1; then
  sha256_of() { shasum -a 256 "$1" | { read -r s _; echo "$s"; }; }
elif command -v sha256sum >/dev/null 2>&1; then
  sha256_of() { sha256sum "$1" | { read -r s _; echo "$s"; }; }
else
  echo "✗ no encontré 'shasum' ni 'sha256sum' — sin ellos no puedo verificar el binario."
  echo "  Instalá coreutils (Linux: apt/dnf install coreutils) y volvé a correr."
  exit 1
fi

# ── 1) plataforma (mismo mapa que el binario: darwin|linux × arm64|x64) ─────────
os="$(uname -s)"
arch="$(uname -m)"
case "$os" in
  Darwin) os_tag="darwin" ;;
  Linux)  os_tag="linux" ;;
  *) echo "✗ SO no soportado: $os (solo macOS y Linux)"; exit 1 ;;
esac
case "$arch" in
  arm64|aarch64) arch_tag="arm64" ;;
  x86_64|amd64)  arch_tag="x64" ;;
  *) echo "✗ arquitectura no soportada: $arch (solo arm64/x64)"; exit 1 ;;
esac
PLATFORM="${os_tag}-${arch_tag}"
ASSET="mjolnir-${PLATFORM}"
echo "· plataforma: ${PLATFORM}"

# ── 2) resolver el TAG concreto ─────────────────────────────────────────────────
# Por qué no usar /releases/latest/download/ para los dos archivos: si un release nuevo
# se publica ENTRE la descarga del binario y la del SHA256SUMS.txt, se compararía un
# binario contra los checksums de OTRA versión → falso fallo (o peor, confusión). Se
# resuelve el tag UNA vez (siguiendo el redirect de /releases/latest) y todo se baja de ahí.
if [ "$VERSION" = "latest" ]; then
  effective="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/${REPO}/releases/latest" 2>/dev/null || true)"
  effective="${effective%%\?*}"   # sin query string
  effective="${effective%/}"      # sin barra final
  # OJO: si el repo NO tiene releases, GitHub redirige a `…/releases` (el listado) y `${x##*/}`
  # devolvería "releases" como si fuera un tag → 404 confuso. Solo aceptamos la forma `…/releases/tag/<X>`.
  case "$effective" in
    */releases/tag/*) TAG="${effective##*/}" ;;
    *)                TAG="" ;;
  esac
  if [ -z "$TAG" ]; then
    echo "✗ no pude resolver el último release de ${REPO} (¿sin releases publicados todavía, o sin red?)."
    echo "  Probá con un tag explícito:  MJOLNIR_VERSION=v1.8.0 bash <(curl -fsSL https://raw.githubusercontent.com/${REPO}/main/install.sh)"
    exit 1
  fi
else
  TAG="$VERSION"
fi
BASE="https://github.com/${REPO}/releases/download/${TAG}"
echo "· versión: ${TAG}"

# ── 3) descarga (binario + checksums) a un temporal ─────────────────────────────
TMP_DIR="$(mktemp -d)"
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

echo "· bajando ${ASSET}…"
if ! curl -fsSL "${BASE}/${ASSET}" -o "${TMP_DIR}/${ASSET}"; then
  echo "✗ no pude bajar ${BASE}/${ASSET}"
  echo "  ¿Existe el asset para tu plataforma en ese release? Mirá https://github.com/${REPO}/releases/tag/${TAG}"
  exit 1
fi

echo "· bajando SHA256SUMS.txt…"
if ! curl -fsSL "${BASE}/SHA256SUMS.txt" -o "${TMP_DIR}/SHA256SUMS.txt"; then
  echo "✗ el release ${TAG} no publica SHA256SUMS.txt — sin checksums NO instalo."
  exit 1
fi

# ── 4) VERIFICACIÓN de checksum (no negociable) ─────────────────────────────────
expected=""
while read -r sum name; do
  # el formato de sha256sum es "<hash>  <archivo>" (el nombre puede venir con '*' de modo binario)
  name="${name#\*}"
  name="${name##*/}"
  if [ "$name" = "$ASSET" ]; then expected="$sum"; break; fi
done < "${TMP_DIR}/SHA256SUMS.txt"

if [ -z "$expected" ]; then
  echo "✗ SHA256SUMS.txt no tiene una línea para ${ASSET} — no puedo verificar. Aborté."
  exit 1
fi

actual="$(sha256_of "${TMP_DIR}/${ASSET}")"
if [ "$actual" != "$expected" ]; then
  echo "✗ CHECKSUM NO COINCIDE para ${ASSET}"
  echo "    esperado: ${expected}"
  echo "    obtenido: ${actual}"
  echo "  NO instalé nada. Reintentá; si persiste, no uses ese binario y reportalo."
  exit 1
fi
echo "✓ checksum verificado (sha256 ${actual})"

# ── 5) instalar (chmod + smoke + mv) ────────────────────────────────────────────
chmod +x "${TMP_DIR}/${ASSET}"

if ! "${TMP_DIR}/${ASSET}" --version >/dev/null 2>&1; then
  echo "✗ el binario descargado no arranca en esta máquina (\`--version\` falló). No instalé nada."
  exit 1
fi

mkdir -p "$BIN_DIR"
# mv dentro del MISMO filesystem = reemplazo atómico; si ya había un mjolnir corriendo, el
# inode viejo sobrevive al proceso vivo y la próxima ejecución toma el nuevo.
mv "${TMP_DIR}/${ASSET}" "${BIN_PATH}.new"
mv -f "${BIN_PATH}.new" "$BIN_PATH"
echo "✓ instalado → ${BIN_PATH}  ($("$BIN_PATH" --version 2>/dev/null || echo '?'))"

# ── 6) registrar el MCP en los editores ─────────────────────────────────────────
# RUTA ABSOLUTA, NO el comando pelado. Por qué: los editores de GUI en macOS los lanza launchd, que NO
# corre path_helper ni sourcea ningún rc file — el editor (y por herencia cada MCP que spawnea) recibe
# un PATH pelado; hay casos reales con exactamente "/usr/bin:/bin:/usr/sbin:/sbin", donde ~/.local/bin
# NO está. Con el comando pelado el MCP anda en Claude Code CLI (que hereda el PATH de tu terminal) y
# FALLA EN SILENCIO en Cursor/Windsurf/Zed abiertos desde el Dock. La doc de MCP lo dice sin vueltas:
# "Always use absolute paths in your configuration."
#
# Y además PATH explícito en el env: la ruta absoluta hace arrancar a mjolnir, pero los SUBPROCESOS que
# mjolnir spawnee heredarían igual el PATH mutilado del editor. El env cubre ese segundo salto.
if [ "${MJOLNIR_NO_MCP:-0}" != "1" ]; then
  MCP_PATH_ENV="${BIN_DIR}:/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"

  # El propio binario sabe registrar TODOS los editores instalados, cada uno en SU formato (las claves
  # no son intercambiables: mcpServers / mcp / context_servers / servers). Es el camino preferido.
  #
  # GATE DE VERSIÓN — no es paranoia: en un binario ANTERIOR a MCP_INSTALL_MIN el subcomando no existe
  # y `mjolnir mcp install` se interpreta como `mjolnir mcp <ruta="install">` → ARRANCA EL SERVIDOR
  # STDIO Y SE CUELGA para siempre, colgando el instalador. Con MJOLNIR_VERSION=v1.9.0 (pinneado) eso
  # es un escenario REAL. El `</dev/null` de abajo es el cinturón además del tirante.
  MCP_INSTALL_MIN="1.13.0"
  installed_ver="$("$BIN_PATH" --version 2>/dev/null | tr -cd '0-9.\n' | head -n1)"
  has_mcp_install=0
  if [ -n "$installed_ver" ] && [ "$(printf '%s\n%s\n' "$MCP_INSTALL_MIN" "$installed_ver" | sort -V | head -n1)" = "$MCP_INSTALL_MIN" ]; then
    has_mcp_install=1
  fi

  if [ "$has_mcp_install" = "1" ] && "$BIN_PATH" mcp install >/dev/null 2>&1 </dev/null; then
    echo "✓ MCP 'mjolnir' registrado en los editores detectados — detalle: mjolnir mcp install --dry-run"
    echo "  verificá desde la perspectiva del EDITOR con: mjolnir doctor"
  elif command -v claude >/dev/null 2>&1 &&
    claude mcp add -s user mjolnir -e "PATH=${MCP_PATH_ENV}" -- "$BIN_PATH" mcp >/dev/null 2>&1 </dev/null; then
    echo "✓ MCP 'mjolnir' registrado en Claude Code (scope user, ruta absoluta) — verificá con: claude mcp list"
  else
    echo "· no pude registrar el MCP automáticamente (¿ya existía?). Snippet para tu .mcp.json:"
    echo "    {\"mcpServers\":{\"mjolnir\":{\"type\":\"stdio\",\"command\":\"${BIN_PATH}\",\"args\":[\"mcp\"],\"env\":{\"PATH\":\"${MCP_PATH_ENV}\"}}}}"
    echo "  (ruta ABSOLUTA a propósito: un comando pelado no resuelve en el PATH que launchd le da a un editor de GUI)"
  fi
fi

# ── 7) PATH + cierre ────────────────────────────────────────────────────────────
case ":${PATH}:" in
  *":${BIN_DIR}:"*) : ;;
  *) echo "⚠ ${BIN_DIR} no está en tu PATH. Agregá esto a ~/.zshrc (o ~/.bashrc) y reabrí la terminal:"
     echo "    export PATH=\"${BIN_DIR}:\$PATH\"" ;;
esac

echo ""
echo "══ LISTO ══"
echo "  mjolnir doctor                      # autodiagnóstico"
echo "  mjolnir index /ruta/a/tu/proyecto   # construye el grafo de hechos"
echo "  mjolnir verdict /ruta/a/tu/proyecto # salud del proyecto"
echo "  mjolnir update                      # actualizar (verifica checksum igual que este instalador)"
echo ""
echo "  El tier FREE funciona completo sin key (1 proyecto)."
echo "  Uso sujeto al EULA: https://github.com/${REPO}/blob/main/EULA.md"
