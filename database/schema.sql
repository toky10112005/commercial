-- Module achat (PostgreSQL)

CREATE TABLE role (
  id   SERIAL PRIMARY KEY,
  name TEXT NOT NULL UNIQUE
);

CREATE TABLE app_user (
  id      SERIAL PRIMARY KEY,
  name    TEXT NOT NULL,
  email   TEXT NOT NULL UNIQUE,
  role_id INT NOT NULL REFERENCES role(id)
);

CREATE TABLE departement (
  id   SERIAL PRIMARY KEY,
  name TEXT NOT NULL
);

CREATE TABLE budget (
  id             SERIAL PRIMARY KEY,
  departement_id INT NOT NULL REFERENCES departement(id),
  year           INT NOT NULL,
  amount         NUMERIC(15,2) NOT NULL CHECK (amount >= 0),
  UNIQUE (departement_id, year)
);

CREATE TABLE fournisseur (
  id      SERIAL PRIMARY KEY,
  name    TEXT NOT NULL,
  contact TEXT
);

CREATE TABLE product (
  id   SERIAL PRIMARY KEY,
  code TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  unit TEXT NOT NULL DEFAULT 'unité'
);

-- Demande d'achat
CREATE TABLE demande_achat (
  id             SERIAL PRIMARY KEY,
  app_user_id   INT NOT NULL REFERENCES app_user(id),
  departement_id INT NOT NULL REFERENCES departement(id),
  date_souhaitee   DATE NOT NULL,
  justification  TEXT NOT NULL,
  status         TEXT NOT NULL DEFAULT 'BROUILLON'
    CHECK (status IN ('BROUILLON','SOUMIS','APPROUVE','REJETE','COMMANDE','TERMINE')),
  created_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE demande_achat_detail (
  id         SERIAL PRIMARY KEY,
  demande_achat_id INT NOT NULL REFERENCES demande_achat(id),
  product_id INT NOT NULL REFERENCES product(id),
  quantity   NUMERIC(12,2) NOT NULL CHECK (quantity > 0)
);

-- Pro-forma
CREATE TABLE proforma (
  id            SERIAL PRIMARY KEY,
  demande_achat_id    INT NOT NULL REFERENCES demande_achat(id),
  fournisseur_id   INT NOT NULL REFERENCES fournisseur(id),
  delivery_days INT,
  conditions    TEXT,
  selected      BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE proforma_detail (
  id              SERIAL PRIMARY KEY,
  proforma_id     INT NOT NULL REFERENCES proforma(id),
  demande_achat_detail_id INT NOT NULL REFERENCES demande_achat_detail(id),
  quantite        NUMERIC(12,2) NOT NULL CHECK (quantite > 0),
  prix_unitaire      NUMERIC(15,2) NOT NULL CHECK (prix_unitaire >= 0)
);

-- Vérification du budget par la finance
CREATE TABLE budget_check (
  id          SERIAL PRIMARY KEY,
  proforma_id INT NOT NULL REFERENCES proforma(id),
  checked_by  INT NOT NULL REFERENCES app_user(id),
  available   BOOLEAN NOT NULL,
  comment     TEXT,
  checked_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Bon de commande
CREATE TABLE boncommande (
  id          SERIAL PRIMARY KEY,
  fournisseur_id INT NOT NULL REFERENCES fournisseur(id),
  proforma_id INT REFERENCES proforma(id),
  version     INT NOT NULL DEFAULT 1,
  status_id   INT NOT NULL REFERENCES status(id),
  created_by  INT NOT NULL REFERENCES app_user(id),
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE status(
    id SERIAL PRIMARY KEY,
    libelle TEXT NOT NULL UNIQUE
);
-- ohatra status:'BROUILLON','SOUMIS','APPROUVE','REJETE','PARTIEL','CLOTURE','VALIDE'

CREATE TABLE boncommande (
  id          SERIAL PRIMARY KEY,
  fournisseur_id INT NOT NULL REFERENCES fournisseur(id),
  proforma_id INT REFERENCES proforma(id),
  version     INT NOT NULL DEFAULT 1,
  status_id   INT NOT NULL REFERENCES status(id),
  created_by  INT NOT NULL REFERENCES app_user(id),
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE boncommande_detail (
  id              SERIAL PRIMARY KEY,
  boncommande_id        INT NOT NULL REFERENCES boncommande(id),
  demande_achat_detail_id INT NOT NULL REFERENCES demande_achat_detail(id),
  product_id      INT NOT NULL REFERENCES product(id),
  quantite        NUMERIC(12,2) NOT NULL CHECK (quantite > 0),
  prix_unitaire      NUMERIC(15,2) NOT NULL CHECK (prix_unitaire >= 0),
  tax_rate        NUMERIC(5,2) NOT NULL DEFAULT 0
);

-- Approbation
CREATE TABLE approbation_niveau (
  id         SERIAL PRIMARY KEY,
  level      INT NOT NULL UNIQUE,
  min_amount NUMERIC(15,2) NOT NULL,   -- borne exclue (sauf N1 qui part de 0)
  max_amount NUMERIC(15,2),            -- borne incluse, NULL = sans limite
  role_id    INT NOT NULL REFERENCES role(id)
);

CREATE TABLE approbation_step (
  id            SERIAL PRIMARY KEY,
  document_type TEXT NOT NULL CHECK (document_type IN ('DA','BC')),
  document_id   INT NOT NULL,
  approbation_niveau_id INT NOT NULL REFERENCES approbation_niveau(id),
  approver_id   INT NOT NULL REFERENCES app_user(id),
  decision      TEXT NOT NULL CHECK (decision IN ('APPROUVE','REJETE')),
  reason        TEXT,
  decided_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Réception
CREATE TABLE reception (
  id               SERIAL PRIMARY KEY,
  boncommande_id         INT NOT NULL REFERENCES boncommande(id),
  delivery_note_no TEXT,
  received_by      INT NOT NULL REFERENCES app_user(id),
  status_id        INT NOT NULL REFERENCES status(id),
  received_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE reception_detail (
  id            SERIAL PRIMARY KEY,
  receipt_id    INT NOT NULL REFERENCES reception(id),
  order_line_id INT NOT NULL REFERENCES boncommande_detail(id),
  qty_received  NUMERIC(12,2) NOT NULL CHECK (qty_received > 0),
  qty_accepted  NUMERIC(12,2) NOT NULL CHECK (qty_accepted >= 0),
  qty_rejected  NUMERIC(12,2) NOT NULL CHECK (qty_rejected >= 0),
  CHECK (qty_received = qty_accepted + qty_rejected)
);

CREATE TABLE retour_fournisseur (
  id              SERIAL PRIMARY KEY,
  reception_detail_id INT NOT NULL REFERENCES reception_detail(id),
  quantity        NUMERIC(12,2) NOT NULL CHECK (quantity > 0),
  reason          TEXT NOT NULL,
  returned_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE type_mouvement (
  id   SERIAL PRIMARY KEY,
  name TEXT NOT NULL UNIQUE
);
-- ex:'RECEPTION','SORTIE','RETOUR','AJUSTEMENT','REBUT','TRANSFERT'

-- Stock : la quantité disponible = somme des mouvements

CREATE TABLE stock (
  product_id INT PRIMARY KEY REFERENCES product(id),
  quantity   NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (quantity >= 0)
);

CREATE TABLE stock_movement (
  id          SERIAL PRIMARY KEY,
  product_id  INT NOT NULL REFERENCES product(id),
  type        INT NOT NULL REFERENCES type_mouvement(id),
  quantity    NUMERIC(12,2) NOT NULL,
  source_type TEXT NOT NULL,
  source_id   INT NOT NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (type, source_type, source_id)  -- une ligne n'entre en stock qu'une fois
);

-- Facture et paiement
CREATE TABLE facture_fournisseur (
  id              SERIAL PRIMARY KEY,
  boncommande_id  INT NOT NULL REFERENCES boncommande(id),
  fournisseur_id  INT NOT NULL REFERENCES fournisseur(id),
  numero          TEXT NOT NULL,
  date_facture    DATE NOT NULL,
  montant_total   NUMERIC(15,2) NOT NULL CHECK (montant_total >= 0),
  statut          TEXT NOT NULL DEFAULT 'A_CONTROLER'
    CHECK (statut IN ('A_CONTROLER','BLOQUEE','VALIDEE','PAYEE')),
  UNIQUE (fournisseur_id, numero)
);

CREATE TABLE facture_detail (
  id                    SERIAL PRIMARY KEY,
  facture_id            INT NOT NULL REFERENCES facture_fournisseur(id),
  boncommande_detail_id INT NOT NULL REFERENCES boncommande_detail(id),
  quantite              NUMERIC(12,2) NOT NULL CHECK (quantite > 0),
  prix_unitaire         NUMERIC(15,2) NOT NULL CHECK (prix_unitaire >= 0)
);

CREATE TABLE payment (
  id         SERIAL PRIMARY KEY,
  facture_id INT NOT NULL REFERENCES facture_fournisseur(id),
  amount     NUMERIC(15,2) NOT NULL CHECK (amount > 0),
  method     TEXT NOT NULL,
  paid_by    INT NOT NULL REFERENCES app_user(id),
  paid_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE audit_log (
  id          SERIAL PRIMARY KEY,
  user_id     INT NOT NULL REFERENCES app_user(id),
  action      TEXT NOT NULL,
  entity_type TEXT NOT NULL,
  entity_id   INT NOT NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
-- ato y trace an ny action d'approbation, reception, facture, paiement, etc.Qui a fait quoi