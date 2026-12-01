# Changelog

Toutes les modifications notables de ce projet seront documentées dans ce fichier.

## [2.0.1] - 2026-12-01

### Changements
- **Identité AutoFlex** : renommage complet de l'application (`AutoFlex`, `com.autoflex.app`), des écrans, des notifications, de l'icône adaptative, des sauvegardes chiffrées `.autoflex` et des builds Android/Windows.
- **Publication & CI/CD** : génération des APKs multi-ABI (`arm64-v8a`, `armeabi-v7a`, `x86_64`, `universal`) et de l'archive portable Windows pour **AutoFlex v2.0.1**.

## [2.0.0] - 2026-11-25

### Nouveautés
- **Interface adaptative Mobile, Tablette & Windows** : barre de navigation modernisée avec le **Plan d'équipe** accessible d'un geste au premier plan, barre latérale sur tablette, et **vue côte-à-côte synchronisée** sur grand écran affichant l'accueil ou le calendrier à gauche et le plan 2D interactif en direct à droite.
- **Nouvel accueil « Ma semaine »** : vue hebdomadaire navigable directement dès l'ouverture avec votre statut du jour, les présences de vos collègues favoris et un accès rapide.
- **Navigation entre les semaines (« Semaine de mes favoris »)** : flèches `<` et `>` avec affichage clair de la semaine consultée et bouton de retour rapide à la semaine courante.
- **Gestion des favoris intégrée au Plan & accueil épuré** : ajout d'un accès direct à la gestion de vos collègues favoris depuis la barre du **Plan**, avec un écran d'Accueil allégé des raccourcis redondants.
- **Synchronisation complète des favoris sur 13 jours** : chargement anticipé de la liste complète de vos favoris et de leurs présences sur l'ensemble des 13 jours à venir, visibles dès l'ouverture sur l'Accueil, le Calendrier et le Plan.
- **Sauvegarde et transfert `.autoflex` v2** : export/import sécurisé de toute votre configuration (règles multi-bureaux, favoris, congés, programmations et préférences) sans déconnecter vos autres appareils.
- **Mises à jour Android allégées & interchangeables** : l'application télécharge automatiquement la version optimisée pour votre téléphone (~21–22 Mo), tout en restant 100 % interchangeable avec l'installateur universel (~61 Mo) sans perte de données.
- **Polices embarquées hors-ligne** : affichage typographique garanti même hors connexion ou derrière un pare-feu d'entreprise.
- **Plan 2D plus fluide et réactif** : affichage et déplacements accélérés sur les grands étages grâce à une mise en page optimisée des salles et des postes.
- **Annulation des mises à jour** : ajout d'un bouton « Annuler » fonctionnel pendant le téléchargement d'une mise à jour, permettant d'interrompre proprement l'opération à tout moment.

### Correctifs
- **Migration transparente depuis les versions 1.x** : récupération automatique de vos préférences, favoris et réservations enregistrées lors de la mise à jour, sans aucune perte de données.
- **Balayage horizontal sur mobile** : maintien du changement d'onglet par balayage horizontal sur petit écran mobile, tout en le désactivant sur le Plan d'équipe et sur grand écran pour préserver la navigation 2D.
- **Indicateur Or des favoris fiabilisé** : un collègue inconnu occupant un poste autrefois attribué à un favori n'apparaît plus surligné en or par erreur, et le retrait d'un favori depuis sa fiche fonctionne de manière fiable dans tous les cas.
- **Préservation du planning au changement de bureau** : changer de bureau principal recalcule instantanément l'affichage (« ici » vs « ailleurs ») tout en conservant intactes vos réservations, vos dates programmées en attente et vos dates bloquées.
- **Ouverture sereine de l'accueil** : correction d'un blocage potentiel au démarrage lorsque l'onglet d'automatisation ou des statistiques est masqué.
- **Réservations automatiques, stockage & session renforcés** : calculs de dates fiabilisés lors des changements d'heure été/hiver, synchronisation fiable entre l'application et le service d'arrière-plan, actualisation propre des sessions simultanées et protection des données hors-ligne.

### Montées de versions & socle technique
- **Socle Flutter & Dart 3** : passage au socle Dart 3.13+ / Flutter 3.47+ avec analyse stricte activée et zéro API dépréciée dans l'application.
- **Chiffrement authentifié & polices locales** : migration vers `cryptography` (AES-256-GCM authentifié + dérivation HKDF-SHA256) et `archive` pour les sauvegardes `.autoflex`, embarquement des polices locales (Roboto, Poppins, FiraCode) et retrait complet d'`encrypt`, `google_fonts` et `pointycastle`.
- **Dépendances majeures** : remplacement de `flutter_markdown` (discontinué) par `flutter_markdown_plus` (1.0.12), montée vers `flutter_local_notifications` 23, `open_filex` 5, `table_calendar` 3.3, `flutter_secure_storage` 11, `workmanager` 0.10 et `flutter_launcher_icons` 0.14 ; suppression des dépendances inutilisées (`cupertino_icons`).
- **Stockage unifié** : unification du stockage local des réservations sur `SharedPreferencesAsync` avec migration transparente.
- **Android multi-ABI & CI/CD** : optimisation R8 / suppression des ressources inutilisées, APKs split par architecture (`arm64-v8a`, `armeabi-v7a`, `universal`) avec versionnement monotone compatible (`2.0.0+20000`), geste de retour prédictif (Android 14+) et pipelines GitHub Actions modernisés sous Node 24 (`checkout@v7`, `setup-java@v6`, `setup-gradle@v6`, `upload-artifact@v7`, `download-artifact@v8`, `action-gh-release@v3` et publication atomique).

## [1.7.0] - 2026-11-23

### Nouveautés
- **Automatisation multi-places par jour** : Associez librement différentes places automatisées aux jours de la semaine indépendamment du bureau sélectionné sur l'accueil, visualisez votre semaine type dans un récapitulatif lisible, profitez d'une détection visuelle des conflits avec confirmation de remplacement, et repérez clairement l'état en pause lorsque l'automatisation est désactivée.
- **Indicateurs hebdomadaires des favoris** : Visualisez le nombre de collègues favoris présents par jour (`⭐ N`) directement sur le plan d'équipe (désactivable depuis les paramètres ou la fenêtre récapitulative), et accédez à tout moment au planning hebdomadaire de vos favoris grâce au bouton Calendrier + Étoile permanent.
- **Calendrier intelligent des jours fériés** : Activez globalement les jours fériés (France, Suisse et Belgique) dans les Paramètres pour profiter d'un badge dédié sur le calendrier et de la suspension automatique des réservations récurrentes les jours chômés.

## [1.6.3] - 2026-11-01

### Correctifs
- Résolution du blocage lors du chargement et du changement d'étage sur le plan d'équipe.
- Fiabilisation de la récupération de la liste des collègues favoris.

## [1.6.2] - 2026-11-01

### Nouveautés
- **Mode hors-ligne transparent** : Consultation fluide de vos réservations, de votre planning et du plan d'équipe même sans connexion Internet.
- **Bandeau d'information hors-ligne** : Affichage d'un bandeau discret vous prévenant dès la perte de réseau et confirmant que vos données locales restent disponibles.
- **Gestion multi-bureaux hors-ligne** : Mémorisation fidèle de chaque bureau réservé, sans perte de nom et sans libellé générique « Ailleurs » lors d'un changement de place sans réseau.

### Correctifs
- **Messages d'erreur conviviaux** : Remplacement des erreurs techniques et des adresses internes par des messages simples et compréhensibles.
- **Fiabilisation du calendrier** : Une réservation échouée en raison d'une coupure réseau n'est plus marquée à tort comme « En attente ».
- **Retour visuel sur les réservations rapides** : Les boutons « Réserver aujourd'hui » et « Réserver demain » indiquent désormais clairement la cause si une réservation ne peut aboutir.
- **Navigation des week-ends sur le plan d'équipe** : Respect strict du masquage des samedis et dimanches avec bascule automatique sur le lundi suivant.
- **Synchronisation immédiate au retour du réseau** : Le bouton d'actualisation du plan d'équipe rétablit instantanément la synchronisation dès que la connexion Internet est retrouvée.

## [1.6.1] - 2026-10-15

### Nouveautés & Évolutions Carte 2D
- **Time-Slider de la Semaine & Cache Haute Performance** :
  - Réglette temporelle animée permettant de naviguer sur l'ensemble de la semaine avec balayage tactile ou curseur souris (scrubbing fluide).
  - Pré-chargement asynchrone et mise en cache intelligente de l'occupation des étages sans latence réseau lors du changement de jour.
- **Mini-Map Radar Interactive** :
  - Silhouette miniature rétractable de l'étage positionnée en bas à gauche avec bouton bascule radar.
  - Projection en temps réel du viewport de la caméra sur le plan avec repositionnement interactif immédiat au toucher / clic.
  - Animation de transition fluide, backdrop interactif et fermeture automatique lors d'un clic extérieur.
- **Coloration Thermique des Salles (Room Heatmap)** :
  - Rendu thermique vectoriel des pièces avec teintes pastel douces adaptées au thème selon le taux d'affluence réel.
  - Badges informatifs de places disponibles par salle et bouton de bascule rapide dans la barre d'outils.

### Correctifs & Réservations Déléguées
- **Résolution de l'Erreur 403 & Gestion Stricte de Propriété** :
  - Distinction formelle entre réservations déléguées créées par l'utilisateur connecté (`isDelegatedByMe`) et réservations effectuées par des tiers pour d'autres collègues (`isDelegatedOther`).
  - Le bouton « Libérer » n'est désormais affiché que si l'utilisateur est légitimement le créateur de la réservation, éliminant les erreurs HTTP 403 Forbidden.
- **Affichage Exhaustif sur le Calendrier & l'Accueil** :
  - Restitution limpide et systématique de l'identité du bénéficiaire et du créateur sous le format unifié : « Réservé pour [X] par [Y] » sur les cartes d'accueil, le planning et les fiches de détails.

### Ergonomie, Barre des Favoris & Cliquabilité
- **Barre Flottante des Favoris Redessinée** :
  - Positionnement au-dessus du radar et des boutons de zoom avec Z-index prioritaire sur les contrôles cartographiques.
  - Déplacement fluide activé exclusivement sur appui long maintenu pour préserver le scroll naturel à 60/120 FPS.
  - Surface tactile active sur 100% de la barre avec morphing et expansion continue sans saut brutal d'affichage.
- **Correction Complète de la Cliquabilité des Popups & Panneaux** :
  - Résolution des conflits d'écouteurs d'événements et des hit-tests sur les boutons du panneau d'occupants déplié (centrage GPS, fiches détails, effacement de recherche, fermeture).
  - Réactivité immédiate au premier tap sur les boutons d'action des bottom sheets de réservation et d'occupants.

## [1.6.0] - 2026-10-11

### Nouveautés & Améliorations
- **Plan d'Équipe 2D & Réservation Intuitive** :
  - Possibilité de réserver un bureau libre directement depuis le plan d'équipe 2D, pour soi-même ou pour un collègue par délégation.
  - Garde de date bloquant les réservations passées ou au-delà de J+13 conformément aux règles de l'API.
  - Action immédiate « Libérer ma place » dans la fiche de détails d'occupant pour annuler sa propre réservation directement depuis la carte.
  - Centrage et zoom automatique fluide de la caméra sur le poste de travail sélectionné ou recherché.
  - Bouton de rafraîchissement manuel avec indicateur en rotation dans la barre d'action supérieure et overlay plein écran de chargement lors des opérations asynchrones.
- **Sélection Intelligente & Persistance des Collègues** :
  - Boîte de dialogue de sélection de collègue (`ColleagueSelectionDialog`) avec détection proactive des collègues déjà assis (« A déjà une place (Desk ...) ») et désactivation des clics pour éviter toute double réservation conflictuelle.
  - Algorithme de fusion intelligent (`mergeFavoriteColleagues`) préservant l'intégrité des collègues externes locaux lors de la synchronisation avec l'annuaire distant.
  - Mémorisation sécurisée de l'adresse email avec conservation lors de la déconnexion si l'option correspondante est active.
- **Programmation en Attente & Cartes d'Accueil Synchronisées** :
  - Persistance granulaire du bureau ciblé (`requested_workspaces` et `requested_workspace_names`) pour chaque date programmée en attente.
  - Remplacement de l'action « Bloquer » par « Supprimer » sur les cartes d'accueil de réservation en attente, permettant une annulation limpide.
  - Synchronisation bidirectionnelle instantanée entre les cartes de l'écran d'accueil, le calendrier et le service d'arrière-plan de l'automate.
  - Priorité stricte donnée aux réservations réelles confirmées sur l'affichage des badges de présence.
- **Navigation Flexible & Gestion des Week-ends** :
  - Navigation jour par jour par flèches `<` et `>` continue sans sauter les samedis et dimanches, même lorsque l'affichage compact des week-ends est coché.
  - Respect strict du paramètre utilisateur autorisant ou bloquant les réservations de poste les samedis et dimanches.
- **Mises à jour Multi-Plateformes** :
  - Détection multi-plateforme des mises à jour : installation directe d'APK sous Android et téléchargement de l'archive ZIP portable sous Windows.
  - Calcul déterministe de l'index des onglets dans les paramètres évitant les décalages ou erreurs d'index hors limites (`RangeError`).

### Correctifs & Robustesse
- **Qualité de Code & Suite de Tests Automatisée** : Zéro avertissement d'analyse statique (`flutter analyze`), prise en charge robuste des environnements de test headless VM sous Windows, et suite de tests unitaires et d'intégration validée à 100%.

## [1.5.1] - 2026-10-10

### Nouveautés & UX
- **Déconnexion à l'Initialisation** : Ajout du bouton de déconnexion en haut à droite de l'écran de configuration initiale (`SetupScreen`) afin de pouvoir changer de compte à tout moment.
- **Optimisation CI/CD** : Retrait de la compilation iOS inutilisée du workflow de Release GitHub Actions pour réduire fortement le temps de génération des versions.

## [1.5.0] - 2026-10-08

### Nouveautés
- **Multi-Plateforme Native** : Unification de l'interface pour supporter simultanément Android et Windows.
- **Portable Windows** : Génération automatique d'une archive .zip sans installation pour Windows à chaque Release.

### Correctifs
- **Favoris au démarrage** : Correction d'un bug majeur empêchant les collègues favoris d'apparaître sur le plan 2D au premier démarrage.

## [1.4.2] - 2026-10-06

### Correctifs (Hotfix)
- **Authentification Zombie** : L'application forçait les utilisateurs à rester dans une session bugguée ("Action impossible") sans jamais les déconnecter lorsque le serveur d'authentification refusait le jeton de rafraîchissement avec une erreur 400 (Bad Request). L'application gère désormais correctement les rejets OAuth2 complets et redirige vers l'écran de connexion.

## [1.4.1] - 2026-10-04

### Correctifs (Hotfix)
- **Authentification** : Correction d'un bug critique qui déconnectait brutalement l'utilisateur et effaçait sa session lorsque le jeton d'accès arrivait à expiration naturelle (Erreur HTTP 401). Le jeton est désormais rafraîchi silencieusement en arrière-plan à la prochaine action.

## [1.4.0] - 2026-10-03

### Nouveautés
- **Réservation pour un collègue** : Possibilité de réserver manuellement un bureau pour quelqu'un d'autre directement depuis l'application (gère intelligemment les collègues internes et les invités externes).
- **Plan d'équipe 2D Interactif** : Nouvelle vue "Où est mon équipe ?" permettant de visualiser en direct le placement des collaborateurs sur un plan de l'étage interactif (avec zoom, déplacement et filtrage).
- **Système de Réservation à l'avance (Automate)** : Possibilité de placer des réservations "En attente" pour les dates lointaines. Un automate en arrière-plan se chargera de valider la réservation dès que la limite des 13 jours de l'API sera levée.
- **Gestion Avancée des Favoris** : Ajout d'un bouton étoile sur l'écran d'accueil pour gérer ses collègues favoris. Les favoris apparaissent en priorité dans les résultats de recherche et sont mis en évidence sur le plan 2D.
- **Réglage de l'Accessibilité (UI Scale)** : Ajout d'une option interne permettant de forcer et de choisir la taille globale de l'interface et des textes, indépendamment des réglages parfois trop grands du téléphone.

### Améliorations UX/UI
- **Cadrage Intelligent (Smart Zoom)** : À l'ouverture de la carte 2D, la caméra se centre automatiquement avec un léger zoom sur votre salle/bureau par défaut. Lors d'un changement d'étage, la caméra effectue un zoom global (Zoom-to-fit) pour afficher tout l'étage sans se perdre dans le vide.
- **Animations de chargement (Shimmer)** : Remplacement des vieilles roues de chargement par des animations fluides de type "Skeleton/Shimmer". Le plan 2D affiche désormais de faux murs architecturaux bien proportionnés pendant le téléchargement des données.
- **Lisibilité du plan** : Agrandissement de la surface des bureaux virtuels. Les initiales illisibles sont remplacées par le format clair "Nom + 1ère lettre du prénom" (ex: DUPONT J.).
- **Filtres intelligents** : Les salles de réunion vides sont désormais masquées par défaut. Le tri des salles se fait intelligemment par densité d'occupation, en plaçant vos favoris en tête de liste.

### Correctifs
- **Déconnexion intempestive (Critique)** : Résolution du bug agaçant qui déconnectait l'utilisateur et détruisait la session lorsqu'il cliquait trop vite (spam) ou qu'une requête réseau échouait. La déconnexion est désormais strictement restreinte à l'expiration réelle du mot de passe (Erreur 401).
- **Perte de l'étage par défaut** : Lors d'une expiration de session, l'application mémorise désormais votre choix de bâtiment, d'étage et de bureau par défaut pour votre prochaine reconnexion.
- **Conflit de défilement (Scroll)** : Correction de la physique de l'écran de configuration initiale. La page scrolle normalement pour les étapes 1 et 2, mais se verrouille lors de l'affichage de la carte 2D pour éviter les conflits tactiles avec le zoom.
- **Débordements visuels (Overflow)** : Réécriture complète de la géométrie de la carte pour empêcher le chevauchement chaotique des salles et supprimer l'alerte "BOTTOM OVERFLOWED" de Flutter.
- **Sauts d'image (Glitch)** : Suppression du saut brutal de la caméra lors de la première interaction tactile avec le plan.
- **Sécurité de Réservation** : L'automate en arrière-plan et la réservation manuelle vérifient désormais si le bureau cible n'est pas déjà occupé par un tiers avant de lancer la requête.
- **Démasquage des erreurs** : L'application affiche désormais la véritable raison de l'échec d'une réservation (ex: "Vous avez déjà une réservation sur ce créneau") au lieu d'afficher aveuglément l'erreur par défaut des 13 jours.

## [1.3.1] - 2026-09-28

### Nouveautés
- **UI/UX** : Ajout du "Pull-to-Refresh" (Tirer pour rafraîchir) sur l'accueil et le calendrier pour une synchronisation manuelle rapide.
- **UI/UX** : Nouvelles transitions premium (Slide + Fade) entre les onglets pour une expérience beaucoup plus fluide, sans lag.
- **Paramètres** : Réorganisation complète de la page en catégories logiques, et possibilité de masquer les onglets Automate/Statistiques.
- **Navigation** : Intégration d'un détecteur de swipe universel pour changer d'onglet d'un coup de pouce sans interférer avec le calendrier.
- **À propos** : Ajout d'un lien cliquable redirigeant vers le dépôt GitHub du projet.

## [1.3.0] - 2026-09-27

### Nouveautés
- **Statistiques** : Refonte complète de l'onglet "Stats". L'application fait désormais la différence entre les réservations automatiques (faites par l'automate) et manuelles (cliquées).
- **Statistiques** : Affichage du pourcentage de fidélité à la place, du nombre moyen de jours de présentiel par mois, et du jour favori.
- **UI/UX** : Remplacement de la barre de chargement au sommet de l'écran par d'élégants "Skeleton Loaders" (animations de Shimmer) lors de la synchronisation des réservations.
- **UI/UX** : Restauration de l'écran de chargement avec les petites phrases amusantes au lancement de l'application.
- **Sécurité** : Ajout d'une protection "Double appui pour quitter" (appuyez deux fois sur Retour pour fermer l'application depuis l'accueil) afin d'éviter les fermetures accidentelles.

### Correctifs
- **Pipeline (GitHub Actions)** : Correction du script d'extraction des notes de version (Changelog) qui échouait à cause d'une interprétation d'expression régulière, laissant les textes de "Release" vides sur GitHub.

## [1.2.2] - 2026-09-27

### Nouveautés
- **Plan 2D** : Ajout de boutons flottants de zoom (+ / -) en bas à droite pour faciliter la navigation à une main.
- **Permissions** : Images d'instructions visuelles (captures d'écran MIUI) intégrées dans les popups d'information pour la Batterie et l'Autostart.
- **Autostart** : Popup de validation manuelle ajoutée après l'ouverture du menu système pour s'assurer que l'utilisateur a bien effectué l'action.

### Correctifs
- **Autostart Xiaomi/Oppo/Huawei** : L'application parvient enfin à forcer l'ouverture du menu natif de démarrage automatique en contournant les restrictions de visibilités d'Android 11+.
- **Plan 2D** : Blocage complet du défilement de la page (`Stepper`) lorsque le plan est affiché, empêchant les conflits tactiles et les sauts d'écran.
- **Plan 2D** : Ajustement de la marge (padding) pour que la carte prenne tout l'espace disponible à gauche.

## [1.2.1] - 2026-09-26

### Nouveautés
- **Permissions** : Le menu d'optimisation de la batterie écoute désormais les changements en temps réel sans nécessiter de popup manuelle (polling asynchrone).

### Correctifs
- **Plan 2D** : Chargement accéléré de la carte via parallélisation des requêtes API (Geometry + Status).
- **Calendrier** : Correction d'un bug d'affichage où désactiver la vue globale désactivait de manière incorrecte l'affichage des bureaux alternatifs.

## [1.2.0] - 2026-09-26

### Nouveautés
- **Transparence d'Occupation** : Le calendrier affiche maintenant une pastille grise avec le nom complet de la personne qui a "volé" votre place habituelle.
- **Plan 2D Intelligent** : Intégration de la géométrie Map/GeoJSON pour un plan interactif lors de la configuration de votre bureau.
- **Mode Ailleurs** : Support complet des pastilles oranges pour visualiser les réservations sur un autre bureau (et possibilité de les annuler d'un clic via l'API).
- **Mode Vacances** : Déclarer des congés supprime désormais automatiquement toutes les réservations confirmées sur la période.

### Optimisations
- **Performances Réseau** : Division par 4 du temps de synchronisation grâce à un pool de connexions HTTP (Keep-Alive) et au multiplexage TLS.
- **Fluidité UI** : Le calendrier ne recharge les données d'occupation que pour l'horizon strict des 13 prochains jours, évitant les ralentissements inutiles.

## [1.1.1] - 2026-09-24

### Nouveautés
- **Écran de Chargement Fun** : Remplacement du spinner basique par un écran animé avec des messages cycliques qui suit l'état réel des API.
- **Configuration Avancée** : Nouvelles options dans les paramètres pour modifier l'heure d'exécution de l'automate et la limite de projection (en jours).
- **Gestion des Dates (Bloquer)** : Possibilité de bloquer manuellement une date spécifique pour empêcher l'automate de réserver ce jour-là.
- **Actions Rapides** : Nouveau menu Bottom Sheet intuitif au clic sur une date du calendrier.

### Correctifs
- **Synchronisation** : L'automate ne synchronise plus inutilement les calendriers en cas de simple retour en arrière depuis les paramètres.

## [1.1.0] - 2026-09-20

### Nouveautés
- **Refonte Interface** : Nouvelle navigation par onglets (`BottomNavigationBar`) séparant proprement le Tableau de bord, le Calendrier et les Paramètres.
- **Assistant de Configuration (`Stepper`)** : Refonte de la sélection du bureau (Bâtiment > Étage > Zone > Place) avec barres de recherche pour filtrer les immenses listes.
- **Personnalisation** : Ajout du support complet du Mode Sombre et sélection parmi 5 thèmes de couleurs premium.
- **Smart Sync** : L'application scanne et synchronise intelligemment les 14 prochains jours sans spammer l'API distante.

### Correctifs
- **API** : Mise à jour des endpoints (`/workspaces/all` et `/buildings`) pour s'aligner sur les changements d'infrastructure du serveur.

## [1.0.0] - 2026-09-15

### Lancement Initial (Refonte Flutter)
- **Migration** : Réécriture complète de l'application depuis le script Python original vers une application mobile Flutter (Android).
- **Pilote Automatique** : Système de `Background Fetch` pour exécuter la réservation silencieusement en tâche de fond tous les jours.
- **Authentification Sécurisée** : Connexion via WebView interceptant les tokens OIDC sans jamais stocker les identifiants de l'utilisateur.
- **Calendrier** : Vue liste des prochains jours permettant d'activer ou désactiver des jours de présence types.
