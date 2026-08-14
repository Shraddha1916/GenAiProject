import contextlib
import logging
import os
from typing import Any

from qdrant_client import (  # type: ignore[import-not-found]  # ty:ignore[unresolved-import]
    AsyncQdrantClient,
    QdrantClient,
)

from private_gpt.settings.settings import Settings

logger = logging.getLogger(__name__)


class QdrantClients:
    client: QdrantClient
    aclient: AsyncQdrantClient

    def __init__(self, client: QdrantClient, aclient: AsyncQdrantClient) -> None:
        self.client = client
        self.aclient = aclient

    def close(self) -> None:
        """Close the sync and async clients."""
        if not self:
            return

        if self.client and hasattr(self.client, "close") and self.client:
            self.client.close()

        logger.debug("Closing Qdrant clients")
        if self.client:
            del self.client
        if self.aclient:
            del self.aclient

    async def aclose(self) -> None:
        """Close the async client."""
        if not self:
            return

        if hasattr(self.aclient, "close"):
            await self.aclient.close()

        logger.debug("Closing async Qdrant client")
        if self.aclient:
            del self.aclient

    def __del__(self) -> None:
        """Ensure the clients are closed when the instance is deleted."""
        with contextlib.suppress(Exception):
            self.close()
            del self


class QdrantClientBuilder:
    @staticmethod
    def build_clients(settings: Settings) -> QdrantClients:
        if settings.qdrant is None:
            client = QdrantClient()
            aclient = AsyncQdrantClient()

            return QdrantClients(
                client=client,
                aclient=aclient,
            )

        config = settings.qdrant.get_parameters(QdrantClient, exclude_none=True)

        if QdrantClientBuilder.is_local_path(config):
            from private_gpt.paths import resolve_data_path

            config = dict(config)
            config["path"] = str(resolve_data_path(config["path"]))
            db_dir = config["path"]

            # Initialize sync local Qdrant client
            client = QdrantClient(**config)
            QdrantClientBuilder.clean_lock(db_dir=db_dir)

            # For local Qdrant, share the loaded instance with AsyncQdrantClient
            # to avoid file locking collisions across sync and async clients on Windows/POSIX.
            try:
                from qdrant_client.local.async_qdrant_local import AsyncQdrantLocal

                aclient = AsyncQdrantClient.__new__(AsyncQdrantClient)
                ac_local = AsyncQdrantLocal.__new__(AsyncQdrantLocal)
                ac_local.force_disable_check_same_thread = True
                ac_local.location = client._client.location
                ac_local.persistent = client._client.persistent
                ac_local.collections = client._client.collections
                ac_local.aliases = client._client.aliases
                ac_local._flock_file = None
                ac_local._closed = False
                aclient._client = ac_local
            except Exception:
                aclient = AsyncQdrantClient(**config)
                QdrantClientBuilder.clean_lock(db_dir=db_dir)

        else:
            client = QdrantClient(**config)
            aclient = AsyncQdrantClient(**config)

        return QdrantClients(
            client=client,
            aclient=aclient,
        )

    @staticmethod
    def is_local_path(config: dict[str, Any]) -> bool:
        return config.get("path") is not None

    @staticmethod
    def clean_lock(db_dir: str) -> None:
        lock_file = os.path.join(db_dir, ".lock")
        try:
            if os.path.exists(lock_file):
                os.remove(lock_file)
        except Exception:
            pass
