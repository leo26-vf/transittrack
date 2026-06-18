"""
Simulateur GPS TransitTrack
Simule plusieurs trackers GT06 avec des positions réelles de Djibouti
"""
import socket
import time
import math
import random
import threading
from datetime import datetime

# ── Positions  de Djibouti ───────────────────────
ROUTES_DJIBOUTI = [
    {
        "name":  "Route 1 — Centre ville",
        "imei":  "03506F8B027A0944",
        "color": "rouge",
        "waypoints": [
            (11.5892, 43.1456),  # Place Mahamoud Harbi
            (11.5910, 43.1470),  # Avenue 13
            (11.5930, 43.1490),  # Quartier Arhiba
            (11.5950, 43.1510),  # Route de Tadjourah
            (11.5970, 43.1530),  # Pont Ambouli 
            (11.5985, 43.1550),  # Aéroport
            (11.5970, 43.1530),  # Retour
            (11.5950, 43.1510),
            (11.5930, 43.1490),
            (11.5910, 43.1470),
            (11.5892, 43.1456),
        ]
    },
    {
        "name":  "Route 2 — Port de Djibouti",
        "imei":  "03506F8B027A0945",
        "color": "bleu",
        "waypoints": [
            (11.5850, 43.1400),  # Port
            (11.5860, 43.1420),  # Zone industrielle
            (11.5870, 43.1440),  # Route du port
            (11.5880, 43.1460),  # Centre
            (11.5870, 43.1440),  # Retour
            (11.5860, 43.1420),
            (11.5850, 43.1400),
        ]
    },
    {
        "name":  "Route 3 — Banlieue nord",
        "imei":  "03506F8B027A0946",
        "color": "vert",
        "waypoints": [
            (11.6050, 43.1600),  
            (11.6030, 43.1580),
            (11.6010, 43.1560),
            (11.5990, 43.1540),
            (11.5970, 43.1520),
            (11.5990, 43.1540),
            (11.6010, 43.1560),
            (11.6030, 43.1580),
            (11.6050, 43.1600),
        ]
    },
]


class TrackerSimulator:
    """Simule un seul tracker GT06"""

    def __init__(self, route: dict):
        self.route     = route
        self.imei      = route['imei']
        self.name      = route['name']
        self.waypoints = route['waypoints']
        self.wp_index  = 0
        self.running   = False
        self.socket    = None
        self.serial    = random.randint(1, 9999)

    def _build_login(self) -> bytes:
        """Construit le message de login GT06"""
        imei_bytes = bytes.fromhex(
            self.imei.replace(':', ''))[:8]
        msg = bytearray([
            0x78, 0x78,       # Header
            0x0D,             # Longueur
            0x01,             # Type login
        ])
        msg.extend(imei_bytes)
        msg.extend([
            (self.serial >> 8) & 0xFF,
            self.serial & 0xFF,
        ])
        checksum = sum(msg[2:]) & 0xFF
        msg.append(checksum)
        msg.extend([0x0D, 0x0A])
        return bytes(msg)

    def _build_position(self, lat: float,
                        lng: float,
                        speed: int) -> bytes:
        """Construit le message de position GT06"""
        now = datetime.now()

        lat_int = int(abs(lat) * 30000)
        lng_int = int(abs(lng) * 30000)

        flags = 0x000C  # N/E

        payload = bytearray([
            0x12,                     # Type position
            now.year - 2000,          # Année
            now.month,                # Mois
            now.day,                  # Jour
            now.hour,                 # Heure
            now.minute,               # Minute
            now.second,               # Seconde
            4,                        # Nb satellites
        ])
        payload.extend(lat_int.to_bytes(4, 'big'))
        payload.extend(lng_int.to_bytes(4, 'big'))
        payload.append(speed)
        payload.extend(flags.to_bytes(2, 'big'))
        payload.extend([
            (self.serial >> 8) & 0xFF,
            self.serial & 0xFF,
        ])

        msg = bytearray([
            0x78, 0x78,
            len(payload),
        ])
        msg.extend(payload)
        msg.extend([0x0D, 0x0A])
        return bytes(msg)

    def _interpolate(self, p1, p2,
                     steps: int) -> list:
        """Interpole entre deux points GPS"""
        points = []
        for i in range(steps):
            t   = i / steps
            lat = p1[0] + (p2[0] - p1[0]) * t
            lng = p1[1] + (p2[1] - p1[1]) * t
            points.append((lat, lng))
        return points

    def run(self, host: str = '127.0.0.1',
            port: int = 5000):
        """Lance le simulateur"""
        self.running = True
        print(f"[{self.name}] Démarrage simulation...")

        while self.running:
            try:
                # Connexion
                self.socket = socket.socket(
                    socket.AF_INET, socket.SOCK_STREAM)
                self.socket.connect((host, port))
                print(f"[{self.name}] Connecté ✓")

                # Login
                login = self._build_login()
                self.socket.send(login)
                time.sleep(0.5)

                try:
                    resp = self.socket.recv(1024)
                    print(f"[{self.name}] Login OK → "
                          f"{resp.hex()}")
                except Exception:
                    pass

                # Envoi des positions
                wp_count = len(self.waypoints)
                idx      = 0

                while self.running:
                    p1 = self.waypoints[idx]
                    p2 = self.waypoints[
                        (idx + 1) % wp_count]

                    # Interpoler entre 2 waypoints
                    steps = 5
                    points = self._interpolate(
                        p1, p2, steps)

                    for lat, lng in points:
                        if not self.running:
                            break

                        # Vitesse aléatoire
                        speed = random.randint(20, 80)

                        pos = self._build_position(
                            lat, lng, speed)
                        self.socket.send(pos)

                        print(
                            f"[{self.name}] "
                            f"GPS → lat={lat:.4f} "
                            f"lng={lng:.4f} "
                            f"speed={speed}km/h"
                        )

                        try:
                            self.socket.recv(1024)
                        except Exception:
                            pass

                        # Intervalle entre positions
                        time.sleep(3)

                    idx = (idx + 1) % wp_count

            except ConnectionRefusedError:
                print(
                    f"[{self.name}] Serveur GPS "
                    f"inaccessible — retry dans 5s...")
                time.sleep(5)
            except Exception as e:
                print(f"[{self.name}] Erreur : {e} "
                      f"— reconnexion dans 5s...")
                time.sleep(5)
            finally:
                if self.socket:
                    try:
                        self.socket.close()
                    except Exception:
                        pass

    def stop(self):
        self.running = False
        if self.socket:
            self.socket.close()


def run_all_simulators(host='127.0.0.1', port=5000):
    """Lance tous les simulateurs en parallèle"""
    simulators = [TrackerSimulator(r)
                  for r in ROUTES_DJIBOUTI]
    threads    = []

    print("=" * 50)
    print("  Simulateur GPS TransitTrack")
    print(f"  Serveur : {host}:{port}")
    print(f"  Trackers : {len(simulators)}")
    print("=" * 50)

    for sim in simulators:
        t = threading.Thread(
            target=sim.run,
            args=(host, port),
            daemon=True
        )
        threads.append(t)
        t.start()
        time.sleep(1)  # Décalage entre connexions

    try:
        while True:
            time.sleep(1)
    except KeyboardInterrupt:
        print("\nArrêt des simulateurs...")
        for sim in simulators:
            sim.stop()


if __name__ == "__main__":
    run_all_simulators()