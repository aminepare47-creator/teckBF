# TechBF v3 — édition 2026

Chaque page est 100% autonome (HTML + CSS + JS à l'intérieur du fichier). Ouvre-les où tu veux, aucune dépendance externe à un dossier `assets/`.

## Mise en place (5 minutes)

1. Crée un projet sur [supabase.com](https://supabase.com) (gratuit).
2. **SQL Editor** → colle le contenu de `schema.sql` → **Run**.
3. **Project Settings → API** → copie ton **Project URL** et ta **anon public key**.
4. Dans **chaque page HTML**, remplace ces deux lignes par tes vraies infos :
   ```js
   const SUPABASE_URL = "https://TON-PROJET.supabase.co";
   const SUPABASE_ANON_KEY = "TA_CLE_ANON_PUBLIC";
   ```
5. Pour devenir administrateur : inscris-toi normalement sur le site, puis dans Supabase → **Authentication → Users**, copie ton UUID, et dans le **SQL Editor** :
   ```sql
   insert into admins (user_id) values ('TON-UUID');
   ```

## Pages

| Fichier | Rôle |
|---|---|
| `index.html` | Accueil |
| `inscription.html` | Inscription technicien (statut "en attente" jusqu'à validation admin) |
| `connexion.html` | Connexion |
| `dashboard.html` | Espace technicien : édition du profil, disponibilité/pause, statistiques, photos |
| `trouver-technicien.html` | Recherche : tri, "près de moi", filtre disponibilité |
| `technicien.html` | Fiche détaillée : avis, galerie, demande avec description, signalement |
| `admin.html` | Validation des inscriptions, signalements, demandes de partenariat |
| `devenir-partenaire.html` | Formulaire entreprises |
| `schema.sql` | À exécuter une fois dans Supabase |

## Fonctionnalités

**Confiance** — avis/notes, badge identité vérifiée, photos de réalisations, délai de réponse, signalement
**Recherche** — tri (récent / mieux noté / plus proche), géolocalisation "près de moi", disponibilité en temps réel, demande avec description
**Espace technicien** — édition complète du profil, upload photos, stats (vues/contacts), mode pause, plusieurs métiers
**Plateforme** — validation admin des inscriptions, page partenaires, mode sombre/clair

## Non inclus (volontairement)

- **Notifications email** : nécessite un backend (Supabase Edge Functions + service d'envoi comme Resend) — hors scope d'un site statique.
- **Traduction Dioula / Mooré** : nécessite une relecture par un locuteur natif pour éviter des erreurs de traduction.
