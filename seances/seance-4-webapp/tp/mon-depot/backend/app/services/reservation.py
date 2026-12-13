from app.core.exceptions import ConflitReservation, RessourceIntrouvable
from app.models.reservation import Reservation
from app.repositories.item import ItemRepository
from app.repositories.reservation import ReservationRepository
from app.repositories.user import UserRepository
from app.schemas.reservation import ReservationCreate


class ReservationService:
    def __init__(
        self,
        reservations: ReservationRepository,
        items: ItemRepository,
        users: UserRepository,
    ) -> None:
        self.reservations = reservations
        self.items = items
        self.users = users

    def obtenir(self, reservation_id: int) -> Reservation:
        reservation = self.reservations.get(reservation_id)
        if reservation is None:
            raise RessourceIntrouvable(f"Réservation {reservation_id} introuvable")
        return reservation

    def lister(self, *, item_id: int | None, skip: int, limit: int) -> list[Reservation]:
        return self.reservations.list_all(item_id=item_id, skip=skip, limit=limit)

    def creer(self, data: ReservationCreate) -> Reservation:
        item = self.items.get(data.item_id)
        if item is None:
            raise RessourceIntrouvable(f"Item {data.item_id} introuvable")
        if self.users.get(data.borrower_id) is None:
            raise RessourceIntrouvable(f"Utilisateur {data.borrower_id} introuvable")
        if not item.disponible:
            raise ConflitReservation("Cet objet n'est pas disponible à la location.")
        if self.reservations.chevauche(data.item_id, data.date_debut, data.date_fin):
            raise ConflitReservation("Cet objet est déjà réservé sur ces dates.")
        return self.reservations.add(Reservation(**data.model_dump()))

    def annuler(self, reservation_id: int) -> Reservation:
        reservation = self.obtenir(reservation_id)
        if reservation.statut != "active":
            raise ConflitReservation("Seule une réservation active peut être annulée.")
        reservation.statut = "annulee"
        return self.reservations.add(reservation)