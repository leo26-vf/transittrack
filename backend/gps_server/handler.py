# gps_server/handler.py
import asyncio
import logging
import os
import django

os.environ.setdefault("DJANGO_SETTINGS_MODULE", "config.settings")
django.setup()

logger = logging.getLogger(__name__)
connected_trackers = {}


async def handle_tracker(reader: asyncio.StreamReader,
                         writer: asyncio.StreamWriter):
    addr = writer.get_extra_info('peername')
    logger.info(f"Nouveau tracker connecté : {addr}")

    imei   = None
    serial = 0

    try:
        while True:
            data = await reader.read(1024)

            if not data:
                logger.info(f"Tracker déconnecté : {addr}")
                break

            from gps_server.parser import (
                parse_gt06,
                build_login_response,
                build_position_response
            )

            logger.debug(f"Reçu brut : {data.hex()}")
            parsed = parse_gt06(data)

            if not parsed:
                logger.warning(f"Message non reconnu : {data.hex()}")
                continue

            # ── LOGIN ─────────────────────────────────────
            if parsed["type"] == "login":
                imei   = parsed["imei"]
                serial = parsed["serial"]

                connected_trackers[imei] = {
                    "writer":  writer,
                    "address": str(addr),
                }

                response = build_login_response(serial)
                writer.write(response)
                await writer.drain()

                logger.info(f"Login OK — IMEI: {imei}")
                await save_tracker_login(imei)

            # ── POSITION GPS ──────────────────────────────
            elif parsed["type"] == "position" and imei:
                logger.info(
                    f"GPS [{imei}] → "
                    f"lat={parsed['latitude']} "
                    f"lng={parsed['longitude']} "
                    f"speed={parsed['speed']}km/h"
                )

                response = build_position_response(serial)
                writer.write(response)
                await writer.drain()

                result = await save_position(imei, parsed)
                if result:
                    logger.info(f"✅ Position sauvegardée ID: {result}")
                else:
                    logger.error(f"❌ Échec sauvegarde position")

            # ── STATUT ────────────────────────────────────
            elif parsed["type"] == "status" and imei:
                logger.info(f"Statut [{imei}] batterie={parsed['battery']}")
                await save_status(imei, parsed)

    except asyncio.CancelledError:
        pass
    except Exception as e:
        logger.error(f"Erreur handle_tracker : {e}")
        import traceback
        traceback.print_exc()
    finally:
        if imei and imei in connected_trackers:
            del connected_trackers[imei]
        writer.close()


async def save_tracker_login(imei: str):
    from asgiref.sync import sync_to_async

    @sync_to_async
    def _save():
        try:
            from vehicles.models import GpsTracker
            tracker, created = GpsTracker.objects.get_or_create(imei=imei)
            tracker.is_online = True
            tracker.save()
            logger.info(
                f"Tracker {'CRÉÉ' if created else 'MIS À JOUR'} "
                f"en DB — IMEI: {imei}"
            )
            return tracker.id
        except Exception as e:
            logger.error(f"Erreur save_tracker_login : {e}")
            import traceback
            traceback.print_exc()
            return None

    return await _save()


async def save_position(imei: str, data: dict):
    from asgiref.sync import sync_to_async

    @sync_to_async
    def _save():
        try:
            from vehicles.models import GpsTracker
            from positions.models import GpsPosition
            from django.utils import timezone
            from datetime import datetime

            # Récupérer ou créer le tracker
            tracker, created = GpsTracker.objects.get_or_create(
                imei=imei,
                defaults={"is_online": True}
            )

            if created:
                logger.info(f"Nouveau tracker créé automatiquement : {imei}")

            # Parser la date/heure
            try:
                dt = datetime.strptime(
                    data["datetime"], "%Y-%m-%d %H:%M:%S"
                )
                dt = timezone.make_aware(dt)
            except Exception:
                dt = timezone.now()

            # Créer la position
            pos = GpsPosition.objects.create(
                tracker   = tracker,
                latitude  = data["latitude"],
                longitude = data["longitude"],
                speed     = data["speed"],
                timestamp = dt,
            )

            logger.info(
                f"Position DB OK — "
                f"ID:{pos.id} "
                f"lat={pos.latitude} "
                f"lng={pos.longitude}"
            )
            return pos.id

        except Exception as e:
            logger.error(f"Erreur save_position : {e}")
            import traceback
            traceback.print_exc()
            return None

    return await _save()


async def save_status(imei: str, data: dict):
    from asgiref.sync import sync_to_async

    @sync_to_async
    def _save():
        try:
            from vehicles.models import GpsTracker
            tracker         = GpsTracker.objects.get(imei=imei)
            tracker.battery = data["battery"]
            tracker.signal  = data["signal"]
            tracker.save()
            logger.info(f"Statut mis à jour — {imei}")
        except GpsTracker.DoesNotExist:
            logger.warning(f"Tracker inconnu pour statut : {imei}")
        except Exception as e:
            logger.error(f"Erreur save_status : {e}")

    await _save()