# Wii Party Foundation

Minimaler Ausgangspunkt für ein eigenes Wii-Party-Spiel auf einer originalen Wii mit Systemversion 4.3E. Der erste Test verwendet zwei unabhängige Wii-Fernbedienungen: Jeder Spieler schaltet seinen eigenen Bereit-Status mit A um.

## Entwicklungsumgebung

Geprüfte Installation auf diesem Mac:

- macOS 26.7.4, Apple Silicon (`arm64`)
- Apple Command Line Tools
- devkitPro Pacman 6.0.2
- devkitPPC r51-1 / GCC 16.2.0
- libogc 3.2.1-1
- `wii-dev` mit Wii-Buildregeln, GameCube-Tools und WiiLoad
- GRRLIB aus dem offiziellen Git-Repository, Commit `248c0eb`
- GRRLIB portlibs: `libgrrlib.a` und `libpngu.a`
- Dolphin Emulator 2612 Universal für macOS, installiert unter `~/Applications/Dolphin.app`

Die globale Shell-Konfiguration wurde nicht verändert. Für jedes neue Terminal im Projekt:

```sh
cd /path/to/WiiGame
source scripts/devkit-env.sh
```

## Build

```sh
cd /path/to/WiiGame
source scripts/devkit-env.sh
make clean
make
```

Das Ergebnis ist:

```text
./wii-party-foundation.dol
```

Der Build verwendet `devkitPPC/wii_rules`, libogc und GRRLIB. Das Projekt nutzt absichtlich noch keine aufwendigen Grafiken; GRRLIB wird nur initialisiert und für die Statusanzeige über die Systemschrift verwendet.

## Eingabetest

Die Wii-Remote-Kanäle sind getrennt:

- Wii Remote 1 / Kanal 0: A toggelt nur Spieler 1
- Wii Remote 2 / Kanal 1: A toggelt nur Spieler 2
- Home auf einer der beiden Fernbedienungen beendet das Programm

Die Statusanzeige zeigt `WAITING - press A`, `READY` und `Both players are ready!`.

## Test in Dolphin

1. Dolphin starten: `open -a "$HOME/Applications/Dolphin.app"`
2. In Dolphin zwei Wii-Remotes aktivieren bzw. konfigurieren.
3. Die erzeugte `wii-party-foundation.dol` in Dolphin öffnen.
4. A auf Remote 1 und Remote 2 unabhängig drücken und prüfen, dass jeweils nur der eigene Status wechselt.

Der Dolphin-CLI-Test kann je nach Dolphin-Version so gestartet werden:

```sh
"$HOME/Applications/Dolphin.app/Contents/MacOS/Dolphin" \
  --exec="$PWD/wii-party-foundation.dol"
```

Falls die `.dol` nicht direkt aus der Kommandozeile geöffnet wird, die Datei über `File > Open` in Dolphin laden.

## Test auf der echten Wii mit WiiLoad

Voraussetzungen: Homebrew Channel läuft, die Wii und der Mac sind im selben Netzwerk, und das Netzwerk-Symbol im Homebrew Channel ist aktiv.

Wii-IP setzen und übertragen:

```sh
source scripts/devkit-env.sh
export WIILOAD=tcp:192.168.1.42
wiiload wii-party-foundation.dol
```

Die Beispiel-IP `192.168.1.42` durch die IP der Wii ersetzen. Alternativ kann die `.dol` über SD-Karte im Homebrew Channel gestartet werden.

## GRRLIB aktualisieren oder neu installieren

Die offizielle GRRLIB-Dokumentation nennt diese Abhängigkeiten:

```sh
sudo dkp-pacman -S --needed --noconfirm \
  libfat-ogc ppc-libpng ppc-freetype ppc-libjpeg-turbo
```

Bei diesem Repository liegt der eigentliche GRRLIB-Makefile eine Ebene tiefer:

```sh
source scripts/devkit-env.sh
sudo env DEVKITPRO=/opt/devkitpro \
  DEVKITPPC=/opt/devkitpro/devkitPPC \
  PATH=/opt/devkitpro/devkitPPC/bin:/opt/devkitpro/tools/bin:$PATH \
  make -C "$PWD/third_party/GRRLIB/GRRLIB" clean all install
```

## Offizielle Quellen

- [devkitPro Pacman Releases](https://github.com/devkitPro/pacman/releases/latest)
- [GRRLIB Repository und Installationsdokumentation](https://github.com/GRRLIB/GRRLIB)
- [Dolphin offizieller Download](https://dolphin-emu.org/download/)
- [Homebrew Channel FAQ / WiiLoad](https://hbc.hackmii.com/faq.php)

## GitHub

Das Projekt verwendet GRRLIB als Git-Submodule. Beim Klonen daher die Submodule mitladen:

```sh
git clone --recurse-submodules https://github.com/<github-user>/WiiGame.git
cd WiiGame
```

Falls das Repository bereits ohne Submodule geklont wurde:

```sh
git submodule update --init --recursive
```

## Nächste Schritte

Noch nicht enthalten sind die drei Minispiele, Lösungsbuchstaben, Story-Sequenzen, animierte Hintergründe und MiiKit. MiiKit wird später als eigener, isolierter Test ergänzt. Vor Tests auf der echten Wii sollte das geplante NAND-Backup mit BootMii als IOS noch durchgeführt werden.
