# Freundschafts-Manager Server

Ein einfacher Python HTTP-Server für den lokalen Netzwerk-Sync der Freundschafts-Manager App.

## Voraussetzungen

- Python 3.x
- Linux/Mac/Windows mit Python installiert

## Installation

1. Dieses Verzeichnis auf deinen Server kopieren
2. Den Pfad zur Backup-Datei anpassen (optional, Standard: `freunde_backup.json` im selben Verzeichnis)

## Starten

```bash
python3 server.py
```

Der Server läuft dann auf Port 8766. Mit der Umgebungsvariable `PORT` kann der Port geändert werden:

```bash
PORT=9000 python3 server.py
```

## Als systemd-Service einrichten (Linux)

Erstelle die Datei `/etc/systemd/system/freundschafts-manager.service`:

```ini
[Unit]
Description=Freundschafts-Manager Server
After=network.target

[Service]
Type=simple
User=DEIN_USERNAME
WorkingDirectory=/pfad/zum/server
ExecStart=/usr/bin/python3 /pfad/zum/server/server.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

Dann aktivieren:

```bash
sudo systemctl daemon-reload
sudo systemctl enable freundschafts-manager
sudo systemctl start freundschafts-manager
```

## API

| Methode | Pfad | Beschreibung |
|---------|------|--------------|
| GET | /freunde | Alle Freunde laden |
| POST | /freunde | Alle Freunde speichern |
| GET | /timestamp | Zeitstempel der letzten Änderung |

## Hinweise

- Der Server ist nur für den Einsatz im lokalen Netzwerk gedacht
- Keine Authentifizierung – nicht öffentlich zugänglich machen!
- Funktioniert auf normalem Android, aber nicht auf GrapheneOS (Network Isolation)
- Für GrapheneOS empfehlen wir den Owncloud/Nextcloud WebDAV-Sync
