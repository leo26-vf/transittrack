# test_gt06.py
import socket
import time


def simulate_tracker():
    s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    s.connect(('127.0.0.1', 5000))
    print("=" * 40)
    print("  Simulateur Tracker GT06 — TransitTrack")
    print("=" * 40)
    print("Connecté au serveur GPS")

    # ── Message LOGIN ──────────────────────────────────────
    login = bytes([
        0x78, 0x78,              # Header
        0x01,                    # Type Login
        0x03, 0x50, 0x6F, 0x8B, # IMEI part 1
        0x02, 0x7A, 0x09, 0x44, # IMEI part 2
        0x00, 0x01,              # Serial
        0xD9, 0x39,              # Checksum
        0x0D, 0x0A               # End
    ])
    s.send(login)
    print("Login envoyé...")
    time.sleep(1)

    resp = s.recv(1024)
    print(f"Réponse serveur : {resp.hex()}")
    print()

    # ── Positions GPS — Djibouti ville ────────────────────
    positions = [
        (11.5892, 43.1456, 45),
        (11.5900, 43.1460, 50),
        (11.5910, 43.1470, 55),
        (11.5920, 43.1480, 40),
        (11.5930, 43.1490, 60),
    ]

    for i, (lat, lng, speed) in enumerate(positions):
        lat_int = int(lat * 30000)
        lng_int = int(lng * 30000)

        # ── Construire message position GT06 ──────────────
        payload = bytearray([
            0x12,           # Type position
            26, 5, 17,      # Date : 2026-05-17
            10, 30, i,      # Heure : 10:30:XX
            4,              # Nb satellites
        ])
        payload.extend(lat_int.to_bytes(4, 'big'))
        payload.extend(lng_int.to_bytes(4, 'big'))
        payload.append(speed)
        payload.extend([0x00, 0x0C])  # Flags N/E
        payload.extend([0x00, i+1])   # Serial

        # Header + longueur + payload + fin
        msg = bytearray([0x78, 0x78, len(payload)])
        msg.extend(payload)
        msg.extend([0x0D, 0x0A])

        s.send(bytes(msg))
        print(f"Position {i+1}/5 envoyée → "
              f"lat={lat} lng={lng} speed={speed}km/h")
        time.sleep(2)

    s.close()
    print()
    print("Simulation terminée ✓")
    print("Vérifie http://127.0.0.1:8000/admin/positions/gpsposition/")


simulate_tracker()