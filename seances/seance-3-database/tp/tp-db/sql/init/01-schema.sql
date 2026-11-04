CREATE TABLE users (
    id SERIAL,
    email VARCHAR(255) NOT NULL,
    password_hash TEXT NOT NULL,
    display_name VARCHAR(80) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT pk_users PRIMARY KEY (id),
    CONSTRAINT uq_users_email UNIQUE (email)
); 

CREATE TABLE items (
    id SERIAL,
    owner_id INTEGER NOT NULL,
    titre VARCHAR(120) NOT NULL,
    description TEXT,
    tarif_jour NUMERIC(10,2) NOT NULL,
    disponible BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT pk_items PRIMARY KEY (id),
    CONSTRAINT fk_items_owner FOREIGN KEY (owner_id)
        REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT chk_items_tarif_jour CHECK (tarif_jour > 0)
);

CREATE TABLE reservations (
    id SERIAL,
    item_id INTEGER NOT NULL,
    borrower_id INTEGER NOT NULL,
    date_debut DATE NOT NULL,
    date_fin DATE NOT NULL, 
    statut VARCHAR(20) NOT NULL DEFAULT 'active',

    CONSTRAINT pk_reservations PRIMARY KEY (id),
    CONSTRAINT fk_reservations_item FOREIGN KEY (item_id)
        REFERENCES items(id) ON DELETE CASCADE,
    CONSTRAINT fk_reservations_borrower FOREIGN KEY (borrower_id)
        REFERENCES users(id) ON DELETE RESTRICT,
    CONSTRAINT chk_reservations_statut
        CHECK (statut IN ('active', 'annulee', 'terminee')),
    CONSTRAINT chk_reservations_dates CHECK (date_fin > date_debut)
); 


