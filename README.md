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
Es ist ein Live-Test ohne Installer und enthält kein zusätzliches Offline-Installationsimage.
Die Live-Sitzung ist temporär; Änderungen gehen beim Herunterfahren verloren.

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
