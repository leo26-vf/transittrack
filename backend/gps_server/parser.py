# gps_server/parser.py
"""
Décodeur protocole GT06 — Compatible Python 3.9+
"""


def parse_gt06(data: bytes):
    """
    Reçoit les bytes bruts du tracker GT06
    Retourne un dict ou None si invalide
    """
    if len(data) < 4:
        return None

    if data[0] != 0x78 or data[1] != 0x78:
        return None

    msg_type = data[2]

    # ── Type 0x01 : Login ─────────────────────────────────
    if msg_type == 0x01:
        imei_raw = data[3:11]
        imei     = imei_raw.hex()
        try:
            serial = int.from_bytes(data[-4:-2], 'big')
        except Exception:
            serial = 0

        return {
            "type":   "login",
            "imei":   imei,
            "serial": serial,
        }

    # ── Type 0x12 / 0x22 / 0x26 : Position GPS ───────────
    if msg_type in (0x12, 0x22, 0x26):
        try:
            year   = data[3] + 2000
            month  = data[4]
            day    = data[5]
            hour   = data[6]
            minute = data[7]
            second = data[8]

            lat_raw = int.from_bytes(data[9:13], 'big')
            lng_raw = int.from_bytes(data[13:17], 'big')

            lat = lat_raw / 30000.0
            lng = lng_raw / 30000.0

            speed = data[17] if len(data) > 17 else 0

            flags = int.from_bytes(data[18:20], 'big') if len(data) > 19 else 0x000C

            # Bit 2 : N ou S
            if not (flags & 0x0004):
                lat = -lat
            # Bit 3 : E ou W
            if not (flags & 0x0008):
                lng = -lng

            return {
                "type":      "position",
                "datetime":  f"{year}-{month:02d}-{day:02d} "
                             f"{hour:02d}:{minute:02d}:{second:02d}",
                "latitude":  round(lat, 6),
                "longitude": round(lng, 6),
                "speed":     speed,
                "flags":     flags,
            }
        except Exception as e:
            return None

    # ── Type 0x13 : Statut batterie ───────────────────────
    if msg_type == 0x13:
        try:
            info_byte = data[3]
            battery   = (info_byte >> 1) & 0x07
            signal    = info_byte & 0x01
            return {
                "type":    "status",
                "battery": battery,
                "signal":  signal,
            }
        except Exception:
            return None

    return None


def build_login_response(serial: int) -> bytes:
    """Réponse au tracker après login réussi"""
    msg = bytearray([
        0x78, 0x78,
        0x05,
        0x01,
        (serial >> 8) & 0xFF,
        serial & 0xFF,
    ])
    checksum = sum(msg[2:]) & 0xFF
    msg.append(checksum)
    msg.extend([0x0D, 0x0A])
    return bytes(msg)


def build_position_response(serial: int) -> bytes:
    """Réponse au tracker après position reçue"""
    msg = bytearray([
        0x78, 0x78,
        0x05,
        0x12,
        (serial >> 8) & 0xFF,
        serial & 0xFF,
    ])
    checksum = sum(msg[2:]) & 0xFF
    msg.append(checksum)
    msg.extend([0x0D, 0x0A])
    return bytes(msg)