from fastapi import APIRouter, Path

from app.api.deps import AvisServiceDep, CurrentUser
from app.models.avis import Avis
from app.schemas.avis import AvisCreate, AvisRead

router = APIRouter(prefix="/reservations", tags=["avis"])


@router.post("/{reservation_id}/avis", response_model=AvisRead, status_code=201)
def publish_avis(
    payload: AvisCreate,
    current_user: CurrentUser,
    service: AvisServiceDep,
    reservation_id: int = Path(ge=1),
) -> Avis:
    return service.publier(
        reservation_id, current_user_id=current_user.id, data=payload
    )
