# Dune Rider, projet Android

GitHub compile le jeu pour vous. Rien à installer sur votre ordinateur.

## 1. Choisir l'identifiant de l'application
Dans `capacitor.config.json`, changez `appId` (par exemple `com.votrenom.dunerider`). Il est définitif une fois l'appli créée sur Google Play.

## 2. Mettre le projet sur GitHub
1. Créez un compte gratuit sur github.com, puis un dépôt **privé** (bouton « New »).
2. « uploading an existing file » : glissez tout le contenu de ce dossier (dossier `.github` compris), puis « Commit changes ».

## 3. Premier test
Onglet **Actions** → « Compiler Android » → **Run workflow**. Quelques minutes plus tard, ouvrez l'exécution et téléchargez `dune-rider-apk-test` en bas de page (c'est l'APK de test). Installez-le sur votre Android. Le jeu se lance en mode paysage, avec des publicités de test.

## 4. Publicités (annonces de test pour l'instant)
Le jeu utilise : une **bannière** sur les menus, une **vidéo plein écran** après certains niveaux et Game Over (au plus une toutes les 90 secondes), et une **vidéo récompensée** pour continuer après un Game Over.
Pour être rémunéré :
1. Compte sur admob.google.com, ajoutez l'application, créez 3 blocs : Bannière, Interstitiel, Récompensé.
2. Dans `admob.json`, remplacez `appId` (forme `ca-app-pub-XXXX~YYYY`) et les 3 identifiants de blocs (forme `ca-app-pub-XXXX/ZZZZ`), puis mettez `"testing": false`.
3. Ne cliquez jamais vous-même sur vos vraies publicités : AdMob peut suspendre le compte.
4. Dans AdMob, créez le message de consentement RGPD (Confidentialité et messagerie).
5. Dans Play Console : déclarez la présence de publicités et l'identifiant publicitaire (Sécurité des données).

## 5. Publier sur Google Play
Clé de signature (une seule fois, sur un ordinateur avec Java) :

    keytool -genkeypair -v -keystore upload.keystore -alias upload -keyalg RSA -keysize 2048 -validity 10000

Encodez-la (`base64 -w0 upload.keystore`, ou sous Windows PowerShell `[Convert]::ToBase64String([IO.File]::ReadAllBytes("upload.keystore"))`) puis, dans GitHub (Settings → Secrets and variables → Actions), créez 4 secrets : `KEYSTORE_BASE64`, `KEY_ALIAS` (upload), `KEYSTORE_PASSWORD`, `KEY_PASSWORD`. Relancez la compilation : `dune-rider-play-store-aab` est le fichier à envoyer à Google Play.
Pour un compte développeur personnel récent, Google exige un test fermé de 12 personnes pendant 14 jours avant la production.

## Réglages du jeu
Tout est dans `www/index.html` : puissance et vitesse max de la moto (`DRV`, `VMAX`), gravité (`GR`), difficulté des niveaux (`buildLevel` : pente `r`, largeur des vides `gapW`).
