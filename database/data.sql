INSERT INTO role (name) VALUES
  ('Demandeur'),             -- 1
  ('Acheteur'),              -- 2
  ('Magasinier'),            -- 3
  ('Comptable'),             -- 4
  ('Chef de service'),       -- 5
  ('Directeur financier'),   -- 6
  ('Directeur général');     -- 7

INSERT INTO app_user (name, email, role_id) VALUES
  ('Rabe Hery',        'hery@entreprise.example',    1),
  ('Rasoa Mialy',      'mialy@entreprise.example',   2),
  ('Rakoto Jean',      'jean@entreprise.example',    3),
  ('Randria Fara',     'fara@entreprise.example',    4),
  ('Andria Tojo',      'tojo@entreprise.example',    5),
  ('Raharison Lalaina','lalaina@entreprise.example', 6),
  ('Razafy Niry',      'niry@entreprise.example',    7);

INSERT INTO departement (name) VALUES
  ('Informatique'),          -- 1
  ('Ressources humaines'),   -- 2
  ('Logistique'),
  ('Finance');            

INSERT INTO budget (departement_id, year, amount) VALUES
  (1, 2026, 20000000),
  (2, 2026,  8000000),
  (3, 2026, 15000000),
  (4, 2026, 10000000);

INSERT INTO fournisseur (name, contact) VALUES
  ('Tana Bureautique', 'contact@tanabureau.example'),
  ('Mada Informatique', 'vente@madainfo.example'),
  ('Océan Fournitures', 'commande@ocean.example');

INSERT INTO product (code, name, unit) VALUES
  ('PAP-A4',  'Papier A4',        'rame'),
  ('STY-BLE', 'Stylo bleu',       'boîte'),
  ('ORD-PORT','Ordinateur portable', 'unité'),
  ('CAR-ENC', 'Cartouche d''encre',  'unité');

INSERT INTO stock (product_id, quantity) VALUES
  (1, 100),  -- Papier A4
  (2, 50),   -- Stylo bleu
  (3, 20),   -- Ordinateur portable
  (4, 30);   -- Cartouche d'encre

INSERT INTO approbation_niveau (level, min_amount, max_amount, role_id) VALUES
  (1,       0, 1000000, 5),
  (2, 1000000, 5000000, 6),
  (3, 5000000,    NULL, 7);
INSERT INTO status (libelle) VALUES
  ('BROUILLON'), ('SOUMIS'), ('APPROUVE'), ('REJETE'),
  ('PARTIEL'), ('CLOTURE'), ('VALIDE');

INSERT INTO type_mouvement (name) VALUES
  ('RECEPTION'), ('SORTIE'), ('RETOUR'), ('AJUSTEMENT'), ('REBUT'), ('TRANSFERT');
