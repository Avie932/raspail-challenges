# Raspail Challenges

Application de suivi des challenges commerciaux de l'agence, hébergée sur GitHub Pages.
Les données (challengers, challenges, scores, chat, fichiers d'aide) sont gardées dans Supabase.

## Fichiers
- `index.html` : l'application.
- `config.js` : l'adresse du projet Supabase, sa clé publique et l'e-mail admin.
- `supabase.js` : la bibliothèque Supabase (copie locale, version 2.120.0).
- `supabase-setup.sql` : le script à lancer une fois dans Supabase (SQL Editor) pour créer les tables et les protections.

## Mise en route
1. Supabase : créer le compte admin (Authentication > Users > Add user, « Auto Confirm User » coché).
2. Supabase : coller `supabase-setup.sql` dans SQL Editor et cliquer « Run ».
3. Remplir `config.js`.
4. GitHub : Settings > Pages > Source « Deploy from a branch », branche `main`, dossier `/ (root)`.

Tout le monde peut consulter. Seul le compte admin (bouton « Connexion admin ») peut modifier.
