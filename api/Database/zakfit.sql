
DROP DATABASE IF EXISTS zakfit_script;
CREATE DATABASE zakfit_script;
USE zakfit_script;

CREATE TABLE utilisateur (
    id_utilisateur INT AUTO_INCREMENT PRIMARY KEY,
    nom_utilisateur VARCHAR(255) NOT NULL,
    prenom_utilisateur VARCHAR(255) NOT NULL,
    email_utilisateur VARCHAR(255) NOT NULL UNIQUE,
    mot_de_passe_hash VARCHAR(255) NOT NULL,
    taille_utilisateur DOUBLE,
    poids_utilisateur DOUBLE,
    sexe_utilisateur VARCHAR(255),
    date_naissance_utilisateur DATE,
    niveau_activite VARCHAR(255),
    objectif_sante VARCHAR(255),
    date_inscription DATETIME NOT NULL
);

CREATE TABLE preference_alimentaire (
    id_preference INT AUTO_INCREMENT PRIMARY KEY,
    libelle_preference VARCHAR(255) NOT NULL UNIQUE
);

CREATE TABLE utilisateur_preference (
    id_utilisateur INT NOT NULL,
    id_preference INT NOT NULL,
    PRIMARY KEY (id_utilisateur, id_preference)
);

CREATE TABLE type_activite (
    id_type_activite INT AUTO_INCREMENT PRIMARY KEY,
    nom_type_activite VARCHAR(255) NOT NULL UNIQUE
);

CREATE TABLE aliment (
    id_aliment INT AUTO_INCREMENT PRIMARY KEY,
    nom_aliment VARCHAR(255) NOT NULL,
    calories_100g DOUBLE NOT NULL,
    proteines_100g DOUBLE NOT NULL,
    glucides_100g DOUBLE NOT NULL,
    lipides_100g DOUBLE NOT NULL,
    est_personnalise TINYINT(1) NOT NULL,
    id_createur INT
);

CREATE TABLE activite (
    id_activite INT AUTO_INCREMENT PRIMARY KEY,
    id_utilisateur INT NOT NULL,
    id_type_activite INT NOT NULL,
    nom_activite VARCHAR(255) NOT NULL,
    duree_minutes INT NOT NULL,
    calories_brulees INT NOT NULL,
    date_activite DATE NOT NULL
);

CREATE TABLE repas (
    id_repas INT AUTO_INCREMENT PRIMARY KEY,
    id_utilisateur INT NOT NULL,
    type_repas VARCHAR(255) NOT NULL,
    date_repas DATE NOT NULL,
    calories_totales INT NOT NULL,
    proteines_totales DOUBLE NOT NULL,
    glucides_totaux DOUBLE NOT NULL,
    lipides_totaux DOUBLE NOT NULL
);

CREATE TABLE ligne_repas (
    id_repas INT NOT NULL,
    id_aliment INT NOT NULL,
    quantite_grammes DOUBLE NOT NULL,
    PRIMARY KEY (id_repas, id_aliment)
);

CREATE TABLE objectif (
    id_objectif INT AUTO_INCREMENT PRIMARY KEY,
    id_utilisateur INT NOT NULL,
    date_creation DATETIME NOT NULL,
    mode_calcul_calories VARCHAR(255) NOT NULL,
    calories_journalieres INT NOT NULL,
    seances_par_semaine INT,
    duree_seance_minutes INT,
    calories_brulees_jour INT
);

CREATE TABLE notification (
    id_notification INT AUTO_INCREMENT PRIMARY KEY,
    id_utilisateur INT NOT NULL,
    type_notification VARCHAR(255) NOT NULL,
    message_notification VARCHAR(255) NOT NULL,
    date_envoi_notification DATETIME NOT NULL,
    est_lue TINYINT(1) NOT NULL
);

CREATE TABLE rappel_parametre (
    id_rappel INT AUTO_INCREMENT PRIMARY KEY,
    id_utilisateur INT NOT NULL,
    type_rappel VARCHAR(255) NOT NULL,
    heure_rappel VARCHAR(255),
    est_actif TINYINT(1) NOT NULL
);

ALTER TABLE utilisateur_preference
ADD CONSTRAINT fk_utilisateur_preference_preference
FOREIGN KEY(id_preference)
REFERENCES preference_alimentaire(id_preference)
ON DELETE CASCADE;

ALTER TABLE utilisateur_preference
ADD CONSTRAINT fk_utilisateur_preference_utilisateur
FOREIGN KEY(id_utilisateur)
REFERENCES utilisateur(id_utilisateur)
ON DELETE CASCADE;

ALTER TABLE aliment
ADD CONSTRAINT fk_aliment_createur
FOREIGN KEY(id_createur)
REFERENCES utilisateur(id_utilisateur)
ON DELETE SET NULL;

ALTER TABLE activite
ADD CONSTRAINT fk_activite_utilisateur
FOREIGN KEY(id_utilisateur)
REFERENCES utilisateur(id_utilisateur)
ON DELETE CASCADE;

ALTER TABLE activite
ADD CONSTRAINT fk_activite_type_activite
FOREIGN KEY(id_type_activite)
REFERENCES type_activite(id_type_activite)
ON DELETE NO ACTION;

ALTER TABLE repas
ADD CONSTRAINT fk_repas_utilisateur
FOREIGN KEY(id_utilisateur)
REFERENCES utilisateur(id_utilisateur)
ON DELETE CASCADE;

ALTER TABLE ligne_repas
ADD CONSTRAINT fk_ligne_repas_aliment
FOREIGN KEY(id_aliment)
REFERENCES aliment(id_aliment)
ON DELETE NO ACTION;

ALTER TABLE ligne_repas
ADD CONSTRAINT fk_ligne_repas_repas
FOREIGN KEY(id_repas)
REFERENCES repas(id_repas)
ON DELETE CASCADE;

ALTER TABLE objectif
ADD CONSTRAINT fk_objectif_utilisateur
FOREIGN KEY(id_utilisateur)
REFERENCES utilisateur(id_utilisateur)
ON DELETE CASCADE;

ALTER TABLE notification
ADD CONSTRAINT fk_notification_utilisateur
FOREIGN KEY(id_utilisateur)
REFERENCES utilisateur(id_utilisateur)
ON DELETE CASCADE;

ALTER TABLE rappel_parametre
ADD CONSTRAINT fk_rappel_parametre_utilisateur
FOREIGN KEY(id_utilisateur)
REFERENCES utilisateur(id_utilisateur)
ON DELETE CASCADE;

INSERT INTO preference_alimentaire (libelle_preference) VALUES ('Halal');
INSERT INTO preference_alimentaire (libelle_preference) VALUES ('Sans gluten');
INSERT INTO preference_alimentaire (libelle_preference) VALUES ('Sans lactose');
INSERT INTO preference_alimentaire (libelle_preference) VALUES ('Végan');
INSERT INTO preference_alimentaire (libelle_preference) VALUES ('Végétarien');

INSERT INTO type_activite (nom_type_activite) VALUES ('CARDIO');
INSERT INTO type_activite (nom_type_activite) VALUES ('MARCHE');
INSERT INTO type_activite (nom_type_activite) VALUES ('MUSCULATION');
INSERT INTO type_activite (nom_type_activite) VALUES ('YOGA');

INSERT INTO utilisateur (nom_utilisateur, prenom_utilisateur, email_utilisateur, mot_de_passe_hash, taille_utilisateur, poids_utilisateur, sexe_utilisateur, date_naissance_utilisateur, niveau_activite, objectif_sante, date_inscription) VALUES ('Durand', 'Camille', 'camille.durand@email.fr', '$2b$12$Ih2YsDFRv5Crgw3Rz3.o4.3uo61nlY3/.11NiQNMGTSImqyjhrpki', 168, 64, 'FEMME', '1990-03-12', 'MODERE', 'PERTE_DE_POIDS', '2026-12-08 08:05:25.476444');

INSERT INTO utilisateur_preference (id_utilisateur, id_preference) VALUES (1, 5);

INSERT INTO aliment (nom_aliment, calories_100g, proteines_100g, glucides_100g, lipides_100g, est_personnalise, id_createur) VALUES ('Amandes', 579, 21, 22, 50, 0, NULL);
INSERT INTO aliment (nom_aliment, calories_100g, proteines_100g, glucides_100g, lipides_100g, est_personnalise, id_createur) VALUES ('Banane', 89, 1.1, 22.8, 0.3, 0, NULL);
INSERT INTO aliment (nom_aliment, calories_100g, proteines_100g, glucides_100g, lipides_100g, est_personnalise, id_createur) VALUES ('Brocoli cuit', 35, 2.4, 7.2, 0.4, 0, NULL);
INSERT INTO aliment (nom_aliment, calories_100g, proteines_100g, glucides_100g, lipides_100g, est_personnalise, id_createur) VALUES ('Flocons d''avoine', 372, 13.5, 58.7, 7, 0, NULL);
INSERT INTO aliment (nom_aliment, calories_100g, proteines_100g, glucides_100g, lipides_100g, est_personnalise, id_createur) VALUES ('Fromage blanc 0 %', 45, 8, 4, 0.2, 0, NULL);
INSERT INTO aliment (nom_aliment, calories_100g, proteines_100g, glucides_100g, lipides_100g, est_personnalise, id_createur) VALUES ('Lentilles cuites', 116, 9, 20, 0.4, 0, NULL);
INSERT INTO aliment (nom_aliment, calories_100g, proteines_100g, glucides_100g, lipides_100g, est_personnalise, id_createur) VALUES ('Pain complet', 247, 13, 41, 3.4, 0, NULL);
INSERT INTO aliment (nom_aliment, calories_100g, proteines_100g, glucides_100g, lipides_100g, est_personnalise, id_createur) VALUES ('Pomme', 52, 0.3, 13.8, 0.2, 0, NULL);
INSERT INTO aliment (nom_aliment, calories_100g, proteines_100g, glucides_100g, lipides_100g, est_personnalise, id_createur) VALUES ('Poulet rôti', 165, 31, 0, 3.6, 0, NULL);
INSERT INTO aliment (nom_aliment, calories_100g, proteines_100g, glucides_100g, lipides_100g, est_personnalise, id_createur) VALUES ('Pâtes cuites', 131, 5, 25, 1.1, 0, NULL);
INSERT INTO aliment (nom_aliment, calories_100g, proteines_100g, glucides_100g, lipides_100g, est_personnalise, id_createur) VALUES ('Riz basmati cuit', 130, 2.7, 28.9, 0.3, 0, NULL);
INSERT INTO aliment (nom_aliment, calories_100g, proteines_100g, glucides_100g, lipides_100g, est_personnalise, id_createur) VALUES ('Saumon cuit', 206, 22, 0, 12, 0, NULL);
INSERT INTO aliment (nom_aliment, calories_100g, proteines_100g, glucides_100g, lipides_100g, est_personnalise, id_createur) VALUES ('Yaourt nature', 59, 3.5, 4.7, 3.3, 0, NULL);
INSERT INTO aliment (nom_aliment, calories_100g, proteines_100g, glucides_100g, lipides_100g, est_personnalise, id_createur) VALUES ('Œuf dur', 155, 12.6, 1.1, 10.6, 0, NULL);
INSERT INTO aliment (nom_aliment, calories_100g, proteines_100g, glucides_100g, lipides_100g, est_personnalise, id_createur) VALUES ('Granola maison', 450, 10, 60, 18, 1, 1);
INSERT INTO aliment (nom_aliment, calories_100g, proteines_100g, glucides_100g, lipides_100g, est_personnalise, id_createur) VALUES ('Houmous maison', 230, 8, 14, 18, 1, 1);

INSERT INTO activite (id_utilisateur, id_type_activite, nom_activite, duree_minutes, calories_brulees, date_activite) VALUES (1, 1, 'Course à pied', 30, 320, '2026-11-26');
INSERT INTO activite (id_utilisateur, id_type_activite, nom_activite, duree_minutes, calories_brulees, date_activite) VALUES (1, 4, 'Yoga', 22, 160, '2026-11-26');
INSERT INTO activite (id_utilisateur, id_type_activite, nom_activite, duree_minutes, calories_brulees, date_activite) VALUES (1, 2, 'Marche', 40, 150, '2026-11-27');
INSERT INTO activite (id_utilisateur, id_type_activite, nom_activite, duree_minutes, calories_brulees, date_activite) VALUES (1, 1, 'Course à pied', 30, 320, '2026-11-28');
INSERT INTO activite (id_utilisateur, id_type_activite, nom_activite, duree_minutes, calories_brulees, date_activite) VALUES (1, 3, 'Séance de renforcement', 45, 280, '2026-11-28');
INSERT INTO activite (id_utilisateur, id_type_activite, nom_activite, duree_minutes, calories_brulees, date_activite) VALUES (1, 4, 'Yoga', 22, 160, '2026-11-29');
INSERT INTO activite (id_utilisateur, id_type_activite, nom_activite, duree_minutes, calories_brulees, date_activite) VALUES (1, 1, 'Course à pied', 30, 320, '2026-11-30');
INSERT INTO activite (id_utilisateur, id_type_activite, nom_activite, duree_minutes, calories_brulees, date_activite) VALUES (1, 1, 'Course à pied', 30, 320, '2026-12-02');
INSERT INTO activite (id_utilisateur, id_type_activite, nom_activite, duree_minutes, calories_brulees, date_activite) VALUES (1, 2, 'Marche', 40, 150, '2026-12-02');
INSERT INTO activite (id_utilisateur, id_type_activite, nom_activite, duree_minutes, calories_brulees, date_activite) VALUES (1, 4, 'Yoga', 22, 160, '2026-12-02');
INSERT INTO activite (id_utilisateur, id_type_activite, nom_activite, duree_minutes, calories_brulees, date_activite) VALUES (1, 1, 'Course à pied', 30, 320, '2026-12-04');
INSERT INTO activite (id_utilisateur, id_type_activite, nom_activite, duree_minutes, calories_brulees, date_activite) VALUES (1, 3, 'Séance de renforcement', 45, 280, '2026-12-05');
INSERT INTO activite (id_utilisateur, id_type_activite, nom_activite, duree_minutes, calories_brulees, date_activite) VALUES (1, 4, 'Yoga', 22, 160, '2026-12-05');
INSERT INTO activite (id_utilisateur, id_type_activite, nom_activite, duree_minutes, calories_brulees, date_activite) VALUES (1, 1, 'Course à pied', 30, 320, '2026-12-06');
INSERT INTO activite (id_utilisateur, id_type_activite, nom_activite, duree_minutes, calories_brulees, date_activite) VALUES (1, 2, 'Marche', 40, 150, '2026-12-07');
INSERT INTO activite (id_utilisateur, id_type_activite, nom_activite, duree_minutes, calories_brulees, date_activite) VALUES (1, 1, 'Course à pied', 30, 320, '2026-12-08');

INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-11-25', 412, 21.064, 63.173, 8.912999999999998);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-11-25', 361, 25.049999999999997, 61.48, 2.468);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-11-25', 313, 16.233999999999998, 43.829, 8.547999999999998);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'COLLATION', '2026-11-26', 128, 1.584, 32.832, 0.432);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-11-26', 412, 21.064, 63.173, 8.912999999999998);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-11-26', 563, 29.915999999999997, 110.38799999999999, 2.076);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-11-26', 346, 15.120000000000001, 66.96000000000001, 3.0960000000000005);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-11-26', 361, 25.049999999999997, 61.48, 2.468);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-11-26', 313, 16.233999999999998, 43.829, 8.547999999999998);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-11-26', 463, 16.29, 76.674, 10.349999999999998);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'COLLATION', '2026-11-27', 128, 1.584, 32.832, 0.432);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-11-27', 563, 29.915999999999997, 110.38799999999999, 2.076);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-11-27', 449, 19.84, 79.52, 6.816);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-11-27', 364, 17.904, 48.431999999999995, 10.928);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-11-27', 346, 15.120000000000001, 66.96000000000001, 3.0960000000000005);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-11-27', 267, 15.32, 26.64, 12);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-11-27', 463, 16.29, 76.674, 10.349999999999998);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'COLLATION', '2026-11-28', 233, 5.934, 27.524, 13.316);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-11-28', 456, 23.28, 69.819, 9.851);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-11-28', 449, 19.84, 79.52, 6.816);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-11-28', 399, 27.68, 67.93, 2.726);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-11-28', 364, 17.904, 48.431999999999995, 10.928);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-11-28', 346, 17.936, 48.42100000000001, 9.446);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-11-28', 267, 15.32, 26.64, 12);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'COLLATION', '2026-11-29', 233, 5.934, 27.524, 13.316);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-11-29', 422, 22.436999999999998, 82.791, 1.557);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-11-29', 456, 23.28, 69.819, 9.851);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-11-29', 259, 11.340000000000002, 50.22, 2.322);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-11-29', 399, 27.68, 67.93, 2.726);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-11-29', 346, 17.936, 48.42100000000001, 9.446);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-11-29', 348, 12.235000000000001, 57.528999999999996, 7.779);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'COLLATION', '2026-11-30', 85, 5.04, 6.768, 4.752);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-11-30', 645, 28.52, 114.30999999999997, 9.798000000000002);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-11-30', 422, 22.436999999999998, 82.791, 1.557);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-11-30', 523, 25.736999999999995, 69.621, 15.709);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-11-30', 259, 11.340000000000002, 50.22, 2.322);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-11-30', 348, 12.235000000000001, 57.528999999999996, 7.779);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-11-30', 383, 22.01, 38.260000000000005, 17.126);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'COLLATION', '2026-12-01', 85, 5.04, 6.768, 4.752);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-12-01', 645, 28.52, 114.30999999999997, 9.798000000000002);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-12-01', 434, 22.16, 66.46000000000001, 9.379999999999999);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-12-01', 523, 25.736999999999995, 69.621, 15.709);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-12-01', 379, 26.3, 64.5, 2.58);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-12-01', 383, 22.01, 38.260000000000005, 17.126);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-12-01', 328, 17.02, 45.92, 8.979999999999999);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'COLLATION', '2026-12-02', 101, 1.254, 25.991999999999997, 0.34199999999999997);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-12-02', 434, 22.16, 66.46000000000001, 9.379999999999999);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-12-02', 446, 23.697, 87.535, 1.645);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-12-02', 379, 26.3, 64.5, 2.58);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-12-02', 274, 11.982000000000001, 53.046, 2.453);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-12-02', 367, 12.905, 60.71199999999999, 8.202);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-12-02', 328, 17.02, 45.92, 8.979999999999999);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'COLLATION', '2026-12-03', 101, 1.254, 25.991999999999997, 0.34199999999999997);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-12-03', 673, 29.76, 119.28, 10.224);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-12-03', 446, 23.697, 87.535, 1.645);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-12-03', 546, 26.855999999999998, 72.648, 16.392);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-12-03', 274, 11.982000000000001, 53.046, 2.453);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-12-03', 401, 22.98, 39.96, 18);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-12-03', 367, 12.905, 60.71199999999999, 8.202);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'COLLATION', '2026-12-04', 178, 4.5600000000000005, 20.96, 10.24);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-12-04', 347, 17.728, 53.168, 7.5040000000000004);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-12-04', 673, 29.76, 119.28, 10.224);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-12-04', 546, 26.855999999999998, 72.648, 16.392);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-12-04', 303, 21.04, 51.60000000000001, 2.064);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-12-04', 263, 13.616000000000001, 36.736, 7.184);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-12-04', 401, 22.98, 39.96, 18);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'COLLATION', '2026-12-05', 178, 4.5600000000000005, 20.96, 10.24);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-12-05', 347, 17.728, 53.168, 7.5040000000000004);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-12-05', 493, 26.190000000000005, 96.73400000000001, 1.818);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-12-05', 303, 13.241999999999999, 58.626000000000005, 2.7110000000000003);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-12-05', 303, 21.04, 51.60000000000001, 2.064);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-12-05', 263, 13.616000000000001, 36.736, 7.184);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-12-05', 405, 14.245000000000001, 67.078, 9.048);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'COLLATION', '2026-12-06', 67, 3.9549999999999996, 5.311, 3.7289999999999996);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-12-06', 493, 26.190000000000005, 96.73400000000001, 1.818);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-12-06', 505, 22.32, 89.46000000000001, 7.667999999999999);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-12-06', 303, 13.241999999999999, 58.626000000000005, 2.7110000000000003);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-12-06', 410, 20.142, 54.486000000000004, 12.294);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-12-06', 304, 17.34, 30.08, 13.75);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-12-06', 405, 14.245000000000001, 67.078, 9.048);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'COLLATION', '2026-12-07', 67, 3.9549999999999996, 5.311, 3.7289999999999996);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-12-07', 499, 25.496, 76.46499999999999, 10.789);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-12-07', 505, 22.32, 89.46000000000001, 7.667999999999999);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-12-07', 434, 30.18, 73.97, 2.9499999999999997);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-12-07', 410, 20.142, 54.486000000000004, 12.294);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-12-07', 304, 17.34, 30.08, 13.75);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-12-07', 379, 19.638, 53.013000000000005, 10.344);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-12-08', 499, 25.496, 76.46499999999999, 10.789);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DINER', '2026-12-08', 434, 30.18, 73.97, 2.9499999999999997);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-12-08', 379, 19.638, 53.013000000000005, 10.344);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-12-08', 386, 13.575, 63.894999999999996, 8.625);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'DEJEUNER', '2026-12-09', 469, 24.93, 91.99, 1.73);
INSERT INTO repas (id_utilisateur, type_repas, date_repas, calories_totales, proteines_totales, glucides_totaux, lipides_totaux) VALUES (1, 'PETIT_DEJEUNER', '2026-12-09', 386, 13.575, 63.894999999999996, 8.625);

INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (1, 3, 143);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (1, 10, 209);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (1, 14, 57);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (2, 6, 209);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (2, 7, 48);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (3, 7, 67);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (3, 8, 114);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (3, 14, 57);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (4, 2, 144);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (5, 3, 143);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (5, 10, 209);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (5, 14, 57);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (6, 3, 144);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (6, 6, 240);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (6, 11, 180);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (7, 3, 180);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (7, 10, 216);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (8, 6, 209);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (8, 7, 48);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (9, 7, 67);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (9, 8, 114);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (9, 14, 57);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (10, 2, 120);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (10, 4, 72);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (10, 13, 150);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (11, 2, 144);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (12, 3, 144);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (12, 6, 240);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (12, 11, 180);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (13, 6, 144);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (13, 11, 160);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (13, 16, 32);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (14, 3, 80);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (14, 11, 144);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (14, 14, 96);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (15, 3, 180);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (15, 10, 216);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (16, 1, 12);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (16, 5, 120);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (16, 15, 32);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (17, 2, 120);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (17, 4, 72);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (17, 13, 150);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (18, 1, 26);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (18, 8, 158);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (19, 3, 158);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (19, 10, 231);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (19, 14, 63);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (20, 6, 144);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (20, 11, 160);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (20, 16, 32);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (21, 6, 231);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (21, 7, 53);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (22, 3, 80);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (22, 11, 144);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (22, 14, 96);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (23, 7, 74);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (23, 8, 126);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (23, 14, 63);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (24, 1, 12);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (24, 5, 120);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (24, 15, 32);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (25, 1, 26);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (25, 8, 158);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (26, 3, 108);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (26, 6, 180);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (26, 11, 135);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (27, 3, 158);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (27, 10, 231);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (27, 14, 63);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (28, 3, 135);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (28, 10, 162);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (29, 6, 231);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (29, 7, 53);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (30, 7, 74);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (30, 8, 126);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (30, 14, 63);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (31, 2, 90);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (31, 4, 54);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (31, 13, 113);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (32, 13, 144);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (33, 6, 207);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (33, 11, 230);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (33, 16, 46);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (34, 3, 108);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (34, 6, 180);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (34, 11, 135);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (35, 3, 115);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (35, 11, 207);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (35, 14, 138);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (36, 3, 135);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (36, 10, 162);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (37, 2, 90);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (37, 4, 54);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (37, 13, 113);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (38, 1, 17);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (38, 5, 173);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (38, 15, 46);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (39, 13, 144);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (40, 6, 207);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (40, 11, 230);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (40, 16, 46);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (41, 3, 150);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (41, 10, 220);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (41, 14, 60);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (42, 3, 115);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (42, 11, 207);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (42, 14, 138);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (43, 6, 220);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (43, 7, 50);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (44, 1, 17);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (44, 5, 173);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (44, 15, 46);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (45, 7, 70);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (45, 8, 120);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (45, 14, 60);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (46, 2, 114);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (47, 3, 150);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (47, 10, 220);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (47, 14, 60);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (48, 3, 114);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (48, 6, 190);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (48, 11, 143);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (49, 6, 220);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (49, 7, 50);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (50, 3, 143);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (50, 10, 171);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (51, 2, 95);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (51, 4, 57);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (51, 13, 119);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (52, 7, 70);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (52, 8, 120);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (52, 14, 60);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (53, 2, 114);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (54, 6, 216);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (54, 11, 240);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (54, 16, 48);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (55, 3, 114);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (55, 6, 190);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (55, 11, 143);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (56, 3, 120);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (56, 11, 216);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (56, 14, 144);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (57, 3, 143);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (57, 10, 171);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (58, 1, 18);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (58, 5, 180);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (58, 15, 48);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (59, 2, 95);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (59, 4, 57);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (59, 13, 119);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (60, 1, 20);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (60, 8, 120);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (61, 3, 120);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (61, 10, 176);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (61, 14, 48);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (62, 6, 216);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (62, 11, 240);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (62, 16, 48);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (63, 3, 120);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (63, 11, 216);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (63, 14, 144);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (64, 6, 176);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (64, 7, 40);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (65, 7, 56);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (65, 8, 96);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (65, 14, 48);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (66, 1, 18);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (66, 5, 180);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (66, 15, 48);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (67, 1, 20);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (67, 8, 120);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (68, 3, 120);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (68, 10, 176);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (68, 14, 48);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (69, 3, 126);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (69, 6, 210);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (69, 11, 158);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (70, 3, 158);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (70, 10, 189);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (71, 6, 176);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (71, 7, 40);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (72, 7, 56);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (72, 8, 96);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (72, 14, 48);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (73, 2, 105);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (73, 4, 63);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (73, 13, 131);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (74, 13, 113);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (75, 3, 126);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (75, 6, 210);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (75, 11, 158);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (76, 6, 162);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (76, 11, 180);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (76, 16, 36);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (77, 3, 158);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (77, 10, 189);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (78, 3, 90);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (78, 11, 162);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (78, 14, 108);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (79, 1, 14);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (79, 5, 135);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (79, 15, 36);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (80, 2, 105);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (80, 4, 63);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (80, 13, 131);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (81, 13, 113);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (82, 3, 173);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (82, 10, 253);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (82, 14, 69);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (83, 6, 162);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (83, 11, 180);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (83, 16, 36);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (84, 6, 253);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (84, 7, 57);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (85, 3, 90);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (85, 11, 162);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (85, 14, 108);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (86, 1, 14);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (86, 5, 135);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (86, 15, 36);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (87, 7, 81);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (87, 8, 138);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (87, 14, 69);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (88, 3, 173);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (88, 10, 253);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (88, 14, 69);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (89, 6, 253);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (89, 7, 57);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (90, 7, 81);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (90, 8, 138);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (90, 14, 69);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (91, 2, 100);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (91, 4, 60);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (91, 13, 125);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (92, 3, 120);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (92, 6, 200);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (92, 11, 150);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (93, 2, 100);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (93, 4, 60);
INSERT INTO ligne_repas (id_repas, id_aliment, quantite_grammes) VALUES (93, 13, 125);

INSERT INTO objectif (id_utilisateur, date_creation, mode_calcul_calories, calories_journalieres, seances_par_semaine, duree_seance_minutes, calories_brulees_jour) VALUES (1, '2026-12-08 08:05:25.587606', 'AUTOMATIQUE', 2000, 4, 45, 500);

INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_MOTIVANT', 'Bienvenue sur ZakFit Camille ! Commence par définir ton objectif.', '2026-12-08 08:05:25.498258', 0);
INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_MOTIVANT', 'Nouvel objectif enregistré : 2000 kcal par jour. C''est parti !', '2026-12-08 08:05:25.590811', 0);
INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_ENCOURAGEMENT', 'Bravo pour ta séance « Course à pied » de 30 minutes !', '2026-12-08 08:05:27.295227', 0);
INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_ENCOURAGEMENT', 'Bravo pour ta séance « Marche » de 40 minutes !', '2026-12-08 08:05:27.320209', 0);
INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_ENCOURAGEMENT', 'Bravo pour ta séance « Course à pied » de 30 minutes !', '2026-12-08 08:05:27.345196', 0);
INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_ENCOURAGEMENT', 'Bravo pour ta séance « Yoga » de 22 minutes !', '2026-12-08 08:05:27.374274', 0);
INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_ENCOURAGEMENT', 'Bravo pour ta séance « Séance de renforcement » de 45 minutes !', '2026-12-08 08:05:27.401822', 0);
INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_ENCOURAGEMENT', 'Bravo pour ta séance « Course à pied » de 30 minutes !', '2026-12-08 08:05:27.427044', 0);
INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_ENCOURAGEMENT', 'Bravo pour ta séance « Course à pied » de 30 minutes !', '2026-12-08 08:05:27.463238', 0);
INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_ENCOURAGEMENT', 'Bravo pour ta séance « Yoga » de 22 minutes !', '2026-12-08 08:05:27.494286', 0);
INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_ENCOURAGEMENT', 'Bravo pour ta séance « Marche » de 40 minutes !', '2026-12-08 08:05:27.559551', 0);
INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_ENCOURAGEMENT', 'Bravo pour ta séance « Course à pied » de 30 minutes !', '2026-12-08 08:05:27.590889', 0);
INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_ENCOURAGEMENT', 'Bravo pour ta séance « Yoga » de 22 minutes !', '2026-12-08 08:05:27.613902', 0);
INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_ENCOURAGEMENT', 'Bravo pour ta séance « Course à pied » de 30 minutes !', '2026-12-08 08:05:27.637500', 0);
INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_ENCOURAGEMENT', 'Bravo pour ta séance « Séance de renforcement » de 45 minutes !', '2026-12-08 08:05:27.664617', 0);
INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_ENCOURAGEMENT', 'Bravo pour ta séance « Marche » de 40 minutes !', '2026-12-08 08:05:27.695003', 0);
INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_ENCOURAGEMENT', 'Bravo pour ta séance « Course à pied » de 30 minutes !', '2026-12-08 08:05:27.722398', 0);
INSERT INTO notification (id_utilisateur, type_notification, message_notification, date_envoi_notification, est_lue) VALUES (1, 'MESSAGE_ENCOURAGEMENT', 'Bravo pour ta séance « Yoga » de 22 minutes !', '2026-12-08 08:05:27.759315', 0);

INSERT INTO rappel_parametre (id_utilisateur, type_rappel, heure_rappel, est_actif) VALUES (1, 'ENTRAINEMENT', NULL, 0);
INSERT INTO rappel_parametre (id_utilisateur, type_rappel, heure_rappel, est_actif) VALUES (1, 'MESSAGE_ENCOURAGEMENT', NULL, 0);
INSERT INTO rappel_parametre (id_utilisateur, type_rappel, heure_rappel, est_actif) VALUES (1, 'MESSAGE_MOTIVANT', NULL, 0);
INSERT INTO rappel_parametre (id_utilisateur, type_rappel, heure_rappel, est_actif) VALUES (1, 'POIDS', NULL, 0);

SELECT type_repas, date_repas, calories_totales
FROM repas
WHERE id_utilisateur = 1
ORDER BY date_repas DESC
LIMIT 5;

SELECT type_repas, SUM(calories_totales) AS calories, SUM(proteines_totales) AS proteines, SUM(glucides_totaux) AS glucides, SUM(lipides_totaux) AS lipides
FROM repas
WHERE id_utilisateur = 1
AND date_repas = (SELECT MAX(date_repas) FROM repas WHERE id_utilisateur = 1)
GROUP BY type_repas;

SELECT type_activite.nom_type_activite AS type, COUNT(*) AS seances, SUM(activite.duree_minutes) AS minutes, SUM(activite.calories_brulees) AS calories
FROM activite, type_activite
WHERE activite.id_type_activite = type_activite.id_type_activite
AND activite.id_utilisateur = 1
GROUP BY type_activite.nom_type_activite
ORDER BY minutes DESC;

SELECT aliment.nom_aliment AS nom, COUNT(*) AS nombre_repas, SUM(ligne_repas.quantite_grammes) AS quantite_grammes
FROM ligne_repas, repas, aliment
WHERE ligne_repas.id_repas = repas.id_repas
AND ligne_repas.id_aliment = aliment.id_aliment
AND repas.id_utilisateur = 1
GROUP BY aliment.id_aliment, aliment.nom_aliment
ORDER BY quantite_grammes DESC
LIMIT 5;
