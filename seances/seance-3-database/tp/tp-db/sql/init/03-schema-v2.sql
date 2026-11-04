
CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE tags (
    id SERIAL,
    label VARCHAR(50) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT pk_tags PRIMARY KEY (id),
    CONSTRAINT uq_tags_label UNIQUE (label),
    CONSTRAINT chk_tags_label_lowercase CHECK (label = LOWER(label))
);

CREATE TABLE item_tags (
    item_id INT NOT NULL,
    tag_id INT NOT NULL,
    
    CONSTRAINT pk_item_tags PRIMARY KEY (item_id, tag_id),
    CONSTRAINT fk_item_tags_item FOREIGN KEY (item_id) REFERENCES items(id) ON DELETE CASCADE,
    CONSTRAINT fk_item_tags_tag FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
);

CREATE INDEX idx_item_tags_item_id ON item_tags(item_id);
CREATE INDEX idx_item_tags_tag_id ON item_tags(tag_id);

CREATE TABLE avis (
    id SERIAL,
    reservation_id INT NOT NULL,
    note INT NOT NULL,
    commentaire TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT pk_avis PRIMARY KEY (id),
    CONSTRAINT uq_avis_reservation_id UNIQUE (reservation_id),
    CONSTRAINT fk_avis_reservation FOREIGN KEY (reservation_id) REFERENCES reservations(id) ON DELETE CASCADE,
    CONSTRAINT chk_avis_note CHECK (note BETWEEN 1 AND 5)
);


CREATE INDEX idx_avis_reservation_id ON avis(reservation_id);

CREATE INDEX idx_items_owner_id ON items(owner_id);
CREATE INDEX idx_reservations_item_id ON reservations(item_id);
CREATE INDEX idx_reservations_borrower_id ON reservations(borrower_id);

ALTER TABLE reservations
ADD CONSTRAINT ex_reservations_no_overlap
EXCLUDE USING GIST (
    item_id WITH =,
    daterange(date_debut, date_fin, '[)') WITH &&
) WHERE (statut = 'active');