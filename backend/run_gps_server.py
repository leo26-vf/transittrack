import asyncio
import logging
import os
import django

os.environ.setdefault("DJANGO_SETTINGS_MODULE", "config.settings")
django.setup()

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [GPS] %(message)s",
    datefmt="%H:%M:%S"
)

logger = logging.getLogger(__name__)

async def main():
    from gps_server.handler import handle_tracker

    server = await asyncio.start_server(
        handle_tracker, "0.0.0.0", 5000
    )

    logger.info("========================================")
    logger.info("  Serveur GPS TransitTrack démarré")
    logger.info("  Écoute sur port 5000")
    logger.info("  En attente des trackers GT06...")
    logger.info("========================================")

    async with server:
        await server.serve_forever()

if __name__ == "__main__":
    asyncio.run(main())