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
Nach der Begrüßung fragt er das Tastaturlayout einschließlich Variante ab,
bevor Verschlüsselungs- oder Benutzerpasswörter eingegeben werden.
Die Auswahl wird im installierten System übernommen. Die zusätzliche Umschaltung
der laufenden Umbriel-Live-Sitzung ist noch nicht angebunden: Der GTK-Installer
ändert dort derzeit nur GNOME-GSettings. Vor Passworteingaben das tatsächlich
aktive Layout im Testfeld prüfen; bei abweichendem Layout nicht fortfahren.
Der Ziel-Boot-Stack bleibt GRUB/OSTree; natives Composefs/systemd-boot ist noch
nicht im SRVB-Image eingerichtet.

Installer-spezifische Dateien liegen in `installer_system_files/` direkt in ihrer
Zielstruktur (`etc/`, `usr/` usw.), analog zu `system_files/` für das normale Image.
Der Live-ISO-Workflow kopiert den Ordner vor dem Bau nach `disk_config/`, damit
Tacklebox ihn zusammen mit dem Customize-Skript einbindet. Das Skript übernimmt
den gesamten Inhalt mit `cp -avf installer_system_files/. /` ins Live-System.

Nur im Live-ISO sind `bootloader-update.service`,
`ublue-os-media-automount.service` und `srvb-flatpak-preinstall.service` maskiert.
Insbesondere werden interne Partitionen dort nicht durch den Automount-Dienst
automatisch schreibbar eingehängt. Das normale Image bleibt unverändert.
`liveuser` darf über die Gruppe `systemd-journal` die Systemjournale lesen,
erhält dadurch aber keine sudo-Rechte:

```bash
journalctl -b -u bootloader-update.service -u ublue-os-media-automount.service --no-pager
```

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
4. Netzwerkverbindung prüfen. `systemctl is-enabled bootloader-update.service
   ublue-os-media-automount.service srvb-flatpak-preinstall.service` muss für
   alle drei Dienste `masked` melden. Auch den Journalzugriff ohne sudo prüfen.
   Diese Anpassungen dürfen nicht ins installierte Zielsystem übernommen werden.

Das ISO ist experimentell; Secure Boot und der grafische Autologin sind nicht
garantiert. Der passwortlose Live-Benutzer ist nur für diese temporäre Sitzung
gedacht; das Live-System nicht als sicheres Mehrbenutzersystem verwenden.
