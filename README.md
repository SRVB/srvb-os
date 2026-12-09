# SRVB OS

<p align="center">
  <img src="system_files/usr/share/plymouth/themes/srvb/logo.png" alt="SRVB OS Logo" width="180">
</p>

<p align="center">
  Ein vorkonfiguriertes Fedora-bootc-Image mit Umbriel / Noctalia.
</p>

Das Image verwendet greetd mit dem Noctalia Greeter als grafischen Login.

## Experimentelles Live-ISO

Der manuell gestartete GitHub-Actions-Workflow **Build experimental live ISO**
erstellt ein UEFI-Live-ISO aus dem veröffentlichten Image `ghcr.io/srvb/srvb-os:latest`.
Das Artefakt `srvb-os-live` enthält das ISO und eine SHA-256-Prüfsumme.
Es enthält den Tuna bootc-Installer, aber kein zusätzliches Offline-Installationsimage.
Die Live-Sitzung ist temporär; Änderungen gehen beim Herunterfahren verloren.

Über **SRVB OS installieren** im Anwendungsmenü lässt sich der Installer starten.
Er lädt `ghcr.io/srvb/srvb-os:latest` aus der Registry; eine Internetverbindung
ist erforderlich. Bei jedem ISO-Bau wird das GTK-Frontend aus dem neuesten
veröffentlichten Tuna-Release geladen, anhand der SHA-256-Prüfsumme aus den
Release-Metadaten geprüft und nur im Live-ISO installiert.
Der Installer legt einen neuen Benutzer an und kopiert keine Live-Flatpaks ins Ziel.
Der Ziel-Boot-Stack bleibt GRUB/OSTree; natives Composefs/systemd-boot ist noch
nicht im SRVB-Image eingerichtet.

Installer-spezifische Dateien liegen in `installer_system_files/` direkt in ihrer
Zielstruktur (`etc/`, `usr/` usw.), analog zu `system_files/` für das normale Image.
Der Live-ISO-Workflow kopiert den Ordner vor dem Bau nach `disk_config/`, damit
Tacklebox ihn zusammen mit dem Customize-Skript einbindet. Das Skript übernimmt
den gesamten Inhalt mit `cp -avf installer_system_files/. /` ins Live-System.

**Achtung: Die Installation löscht den ausgewählten Datenträger.**
Zunächst ausschließlich in einer UEFI-VM mit einem separaten, leeren
Testdatenträger (mindestens 50 GiB) testen. Die Installer-Integration ist noch
nicht durch eine vollständige Installation mit anschließendem Ziel-Boot bestätigt.

Vor der Verwendung auf Hardware das ISO in einer UEFI-VM testen:

1. Nach Änderungen am Image zunächst den Workflow **Build container image**
   erfolgreich abschließen lassen; erst danach das Live-ISO bauen.
2. Das Artefakt herunterladen und mit `sha256sum -c SHA256SUMS` prüfen.
3. Das ISO mit UEFI-Firmware in einer VM starten und prüfen, ob `liveuser`
   automatisch in Umbriel/Noctalia angemeldet wird. Nach dem Abmelden soll
   der Noctalia Greeter erscheinen.
4. Netzwerkverbindung und `systemctl is-enabled srvb-flatpak-preinstall.service`
   prüfen; der Dienst muss `masked` melden. Er bleibt im normalen Image aktiviert.

Das ISO ist experimentell; Secure Boot und der grafische Autologin sind nicht
garantiert. Der passwortlose Live-Benutzer ist nur für diese temporäre Sitzung
gedacht; das Live-System nicht als sicheres Mehrbenutzersystem verwenden.
