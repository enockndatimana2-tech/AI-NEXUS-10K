"""HTTP routes for the curated AI integration discovery catalog."""
from fastapi import APIRouter, Depends, HTTPException, Query


def create_discovery_router(integration_model, create_integration, require_admin):
    from .discovery import discover_candidates

    router = APIRouter(prefix="/api/v1/discovery", tags=["discovery"])

    @router.get("/candidates")
    def candidates(
        q: str | None = Query(default=None, max_length=120),
        category: str | None = Query(default=None, max_length=80),
    ):
        return {"items": discover_candidates(q, category), "count": len(discover_candidates(q, category))}

    @router.post(
        "/import/{candidate_id}",
        dependencies=[Depends(require_admin)],
    )
    def import_candidate(candidate_id: str):
        matches = [item for item in discover_candidates() if item["id"] == candidate_id]
        if not matches:
            raise HTTPException(status_code=404, detail="Discovery candidate not found.")
        candidate = matches[0]
        payload = integration_model(
            name=candidate["name"],
            description=candidate["description"],
            category=candidate["category"],
            provider=candidate["provider"],
            docs_url=candidate["docs_url"],
            status="listed",
            capabilities=candidate["capabilities"],
        )
        # Importing only creates a listed registry record; it never activates a provider.
        return create_integration(payload)

    return router
