# gps_server/server.py
import asyncio
import logging
import django
import os

logger = logging.getLogger(__name__)

GPS_HOST = "0.0.0.0"   # Écouter sur toutes les interfaces
GPS_PORT = 5000        # Port standard GT06


async def start_gps_server():
    """
    Démarre le serveur TCP qui écoute les trackers GT06
    S'exécute en parallèle avec Django
    """
    from .handler import handle_tracker

    server = await asyncio.start_server(
        handle_tracker,
        GPS_HOST,
        GPS_PORT
    )

    addr = server.sockets[0].getsockname()
    logger.info(f"Serveur GPS démarré sur {addr[0]}:{addr[1]}")
    logger.info(f"En attente des trackers GT06...")

    async with server:
        await server.serve_forever()


if __name__ == "__main__":
    # Pour tester le serveur seul
    logging.basicConfig(
        level=logging.INFO,
        format='%(asctime)s [%(levelname)s] %(message)s'
    )
    asyncio.run(start_gps_server())