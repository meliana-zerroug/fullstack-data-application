from datetime import date
from typing import Annotated

from fastapi import APIRouter, Form, Request
from fastapi.responses import RedirectResponse, Response

from app.api_client import ApiError, api_client
from app.templating import templates
from app.auth import Token

router = APIRouter()


@router.post("/items/{item_id}/reservations")
def reserver(
    request: Request,
    item_id: int,
    date_debut: Annotated[date, Form()],
    date_fin: Annotated[date, Form()],
    token: Token,
) -> Response:
    try:
        api_client.create_reservation(token,item_id, date_debut, date_fin)
    except ApiError as exc:
        if exc.status_code not in (409, 422):
            raise  
        item = api_client.get_item(item_id)
        reservations = api_client.list_reservations(token,item_id)
        return templates.TemplateResponse(
            request,
            "items/detail.html",
            {
                "item": item,
                "reservations": reservations,
                "erreurs": exc.messages(),
                "saisie": {"date_debut": date_debut, "date_fin": date_fin},
            },
            status_code=exc.status_code,
        )
    return RedirectResponse(f"/items/{item_id}?reservation=ok", status_code=303)


@router.post("/reservations/{reservation_id}")
def changer_statut(
    reservation_id: int,
    item_id: Annotated[int, Form()],
    statut: Annotated[str, Form()],
    token: Token,
) -> Response:
    try:
        api_client.cancel_reservation(token,reservation_id)
    except ApiError as exc:
        if exc.status_code != 409:
            raise
        return RedirectResponse(f"/items/{item_id}?annulation=deja", status_code=303)
    return RedirectResponse(f"/items/{item_id}?annulation=ok", status_code=303)