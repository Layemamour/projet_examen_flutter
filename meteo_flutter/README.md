# Gestion Meteo Flutter

Projet Flutter realise dans le cadre de l'examen de Developpement Mobile L3GL ISI 2026.

## Membres du groupe
- Samba Gueye
- Serigne Saliou Fall
- Serigne Mamour Diakhate Laye Mbengue

## Lien GitHub
- Repository: `A_COMPLETER`

## Fonctionnalites principales
- Ecran d'accueil avec message d'introduction et bouton de lancement
- Splash screen anime
- Ecran principal avec jauge de progression animee
- Messages d'attente dynamiques pendant le chargement
- Recuperation des donnees meteo pour 5 villes
- Tableau meteo interactif (tri + selection d'une ville)
- Page details d'une ville
- Carte OpenStreetMap + ouverture Google Maps
- Gestion d'erreur avec bouton de retry
- Mode clair / sombre
- Bouton `Recommencer` apres chargement complet
- Cache local en mode hors ligne (SharedPreferences)

## Technologies utilisees
- Flutter / Dart
- Riverpod (gestion d'etat)
- Retrofit + Dio (API REST)
- OpenWeather API
- flutter_map + latlong2 (carte)
- url_launcher (Google Maps)
- SharedPreferences (cache local)
- vibration (retour haptique)

## Lancer le projet

```bash
flutter pub get
flutter run
```

## Verification qualite

```bash
flutter analyze
flutter test
```

## Structure du projet

```text
lib/
|-- models/
|-- repositories/
|-- services/
|-- themes/
|-- utils/
|-- viewmodels/
|-- views/
`-- widgets/
```

## Captures d'ecran
- Accueil: `A_AJOUTER`
- Chargement avec jauge: `A_AJOUTER`
- Tableau meteo: `A_AJOUTER`
- Details ville + carte: `A_AJOUTER`

## Consignes examen - verification rapide
- [x] Ecran d'accueil
- [x] Jauge animee + messages dynamiques
- [x] Appels API meteo pour 5 villes
- [x] Tableau interactif
- [x] Page details + Google Maps
- [x] Gestion des erreurs + retry
- [x] Mode clair/sombre
- [x] Bouton Recommencer
- [x] Noms des membres dans README
- [ ] Lien GitHub remplace dans la section "Lien GitHub"
- [ ] Envoi du lien par Telegram avec les noms
