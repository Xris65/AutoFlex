# AutoFlex (Android & Windows) 🚀

> [!IMPORTANT]
> **Avertissement / Disclaimer**
>
> **AutoFlex** est un projet communautaire **non officiel**, indépendant et **non affilié à ROOMZ**.
> - **100 % local** sur Android & Windows : vos identifiants ne sont saisis que sur la page officielle `login.roomz.io` via la WebView native de votre appareil, **sans aucun serveur tiers ni intermédiaire**.
> - Toutes les requêtes métier communiquent directement avec l'API officielle (`api.my.roomz.io` et `login.roomz.io`). Seule la vérification optionnelle des mises à jour contacte **GitHub Releases**.
> - Ce logiciel est fourni tel quel, à utiliser **aux risques de l'utilisateur** et dans le respect des règles internes de votre organisation ainsi que des conditions générales d'utilisation (CGU) de ROOMZ.

AutoFlex est une application **Android & Windows** conçue pour faciliter la consultation de votre planning et automatiser vos réservations de bureau flex-office.

<p align="center">
  <img src="app/assets/icon.jpg" width="150" alt="AutoFlex Icon" style="border-radius:20px"/>
</p>

## ✨ Fonctionnalités principales

- **Interface adaptative Mobile & Desktop (Material 3)** :
  - Navigation optimisée sur Android et vue côte-à-côte synchronisée sous Windows (Accueil / Calendrier à gauche et Plan d'équipe 2D en direct à droite).
  - Nouvel accueil **« Ma semaine »** avec vue hebdomadaire navigable, statut du jour et présence de vos collègues favoris.
- **Pilote Automatique & Multi-places** :
  - Définissez vos jours de présence et associez librement différents bureaux selon les jours de la semaine.
  - Exécution silencieuse en arrière-plan sur Android (`Workmanager`) ou déclenchement manuel pour réserver jusqu'à 13 jours à l'avance, avec respect des jours fériés (France, Suisse, Belgique).
- **Plan 2D Interactif & Configuration Intelligente** :
  - Choisissez votre bâtiment et votre étage, puis sélectionnez votre bureau directement sur la **carte 2D interactive** (zoom, mini-map radar, coloration thermique des salles, réglette temporelle de la semaine).
- **Calendrier Intégré & Délégation** :
  - Visualisez vos réservations confirmées, vos programmations en attente, vos créneaux occupés par des tiers (avec affichage de l'occupant) et vos réservations « Ailleurs ».
  - Réservez un poste libre pour vous-même ou pour un collègue (interne ou invité).
- **Gestion des Congés 🏖️ & Mode Hors-Ligne** :
  - Déclarez une période d'absence pour annuler les réservations concernées et suspendre l'automatisation.
  - Consultez vos réservations et le dernier plan d'étage mis en cache même sans connexion Internet.
- **Sauvegarde & Transfert `.autoflex` chiffré** :
  - Exportez et importez votre configuration complète (règles, favoris, congés, préférences) via un code chiffré localement en **AES-256-GCM**.
- **Assistant de Permissions Android & Mises à jour intégrées** :
  - Écran dédié pour configurer l'exclusion d'optimisation batterie, le démarrage automatique (Xiaomi, Huawei, Oppo, etc.) et les notifications.
  - Vérification optionnelle des nouvelles versions sur GitHub Releases (APK multi-ABI sur Android, archive ZIP portable sous Windows).

## 🚀 Installation & Compilation

### Prérequis
- [Flutter](https://docs.flutter.dev/get-started/install) (`>= 3.47.0`, Dart SDK `^3.13.4`)
- Android SDK (pour la compilation Android) et/ou Visual Studio + Microsoft Edge WebView2 Runtime (pour Windows)

### Cloner et installer les dépendances
```bash
git clone https://github.com/Xris65/AutoFlex.git
cd AutoFlex/app
flutter pub get
```

### Compiler pour Android (APK multi-ABI)
```bash
flutter build apk --release --split-per-abi
```
Les APK générés (`arm64-v8a`, `armeabi-v7a`, `x86_64`) se trouvent dans `app/build/app/outputs/flutter-apk/`.

### Compiler pour Windows (Desktop)
```bash
flutter build windows --release
```
L'exécutable natif est généré dans `app/build/windows/x64/runner/Release/`.

### Exécuter l'analyse statique et les tests
```bash
cd app
flutter analyze
flutter test
```

## 🔒 Sécurité et Vie Privée

- **Aucun stockage de mot de passe** : la connexion passe exclusivement par la page officielle `login.roomz.io` dans la WebView native (`webview_flutter` sur Android/iOS, `webview_windows` / Edge WebView2 sur Windows).
- **Stockage local chiffré** : le jeton de rafraîchissement OAuth2 est conservé localement dans le coffre sécurisé du système (`flutter_secure_storage`).
- **Zéro serveur tiers** : toutes les requêtes API partent directement de votre appareil vers `login.roomz.io` et `api.my.roomz.io`. Aucune télémétrie ni proxy externe n'est utilisé.
