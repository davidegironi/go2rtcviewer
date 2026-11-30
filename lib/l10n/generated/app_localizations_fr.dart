// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Go2RTC Viewer';

  @override
  String get appDescription => 'Visualisez les caméras de vos serveurs Go2RTC.';

  @override
  String get notOfficial =>
      'Projet indépendant. Pas une application officielle Go2RTC.';

  @override
  String get menuAccounts => 'Comptes';

  @override
  String get menuSettings => 'Paramètres';

  @override
  String get menuAbout => 'À propos';

  @override
  String get menuOpen => 'Ouvrir le menu de navigation';

  @override
  String get loginTitle => 'Connexion à Go2RTC';

  @override
  String get serverUrl => 'URL du serveur';

  @override
  String get serverUrlHint => 'http://192.168.1.100:1984';

  @override
  String get username => 'Nom d\'utilisateur';

  @override
  String get usernameHint => 'Identifiant Go2RTC';

  @override
  String get password => 'Mot de passe';

  @override
  String get passwordHint => 'Mot de passe Go2RTC';

  @override
  String get signIn => 'Se connecter';

  @override
  String get retry => 'Réessayer';

  @override
  String get chooseAccount => 'Choisir un autre compte';

  @override
  String get restoreFailed =>
      'Échec de la connexion. Vos comptes sont enregistrés ; réessayez ou choisissez un autre compte.';

  @override
  String get camerasTitle => 'Caméras';

  @override
  String get cameraFilter => 'Filtrer les caméras';

  @override
  String get noMatchingCameras => 'Aucune caméra ne correspond au filtre';

  @override
  String get accountsTitle => 'Comptes';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get aboutTitle => 'À propos';

  @override
  String get selectAccount => 'Sélectionner';

  @override
  String get removeAccount => 'Supprimer';

  @override
  String get removeAccountConfirm =>
      'Voulez-vous vraiment supprimer ce compte ? Les identifiants enregistrés et toutes les captures associées seront supprimés. La configuration du serveur Go2RTC ne sera pas modifiée.';

  @override
  String get cancel => 'Annuler';

  @override
  String get noAccounts => 'Aucun compte configuré';

  @override
  String get noStreams => 'Aucun flux disponible';

  @override
  String get refresh => 'Actualiser';

  @override
  String get statusOk => 'Connecté';

  @override
  String get statusError => 'Erreur de connexion';

  @override
  String get statusLoading => 'Connexion...';

  @override
  String get statusNoConnection => 'Inaccessible';

  @override
  String get statusUnknown => 'Inconnu';

  @override
  String get streamLoading => 'Connexion au flux...';

  @override
  String get muteAudio => 'Couper le son';

  @override
  String get enableAudio => 'Activer le son';

  @override
  String get audioUnavailable => 'Aucun audio compatible disponible';

  @override
  String get audioSaveFailed =>
      'Impossible d\'enregistrer la préférence audio. Veuillez réessayer.';

  @override
  String get streamError => 'Impossible d\'afficher ce flux';

  @override
  String get backToCameras => 'Retour aux caméras';

  @override
  String get retryStream => 'Réessayer la connexion';

  @override
  String get noSnapshot => 'Pas encore de capture';

  @override
  String cameraPosition(String stream, int position, int total) {
    return '$stream — $position / $total';
  }

  @override
  String get theme => 'Thème';

  @override
  String get cameraView => 'Vue des caméras';

  @override
  String get cameraViewList => 'Liste';

  @override
  String get cameraViewSmallTiles => 'Petites tuiles';

  @override
  String get cameraViewMediumTiles => 'Tuiles moyennes';

  @override
  String get cameraViewLargeTiles => 'Grandes tuiles';

  @override
  String get themeSystem => 'Par défaut du système';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeLight => 'Clair';

  @override
  String get aspectRatio => 'Ratio d\'affichage';

  @override
  String get aspectKeep => 'Conserver';

  @override
  String get aspectCover => 'Remplir';

  @override
  String get aspectStretch => 'Étirer';

  @override
  String get language => 'Langue';

  @override
  String get languageSystem => 'Langue du système';

  @override
  String get languageEn => 'English';

  @override
  String get languageIt => 'Italiano';

  @override
  String get languageEs => 'Español';

  @override
  String get languageFr => 'Français';

  @override
  String get languageRu => 'Русский';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get license =>
      'Les informations de licence sont disponibles dans le dépôt du projet.';

  @override
  String get invalidUrl =>
      'URL du serveur invalide. Utilisez une adresse complète http:// ou https://.';

  @override
  String get notLoggedIn =>
      'Échec de l\'authentification : vérifiez l\'identifiant et le mot de passe Go2RTC.';

  @override
  String get serverNotReachable =>
      'Serveur inaccessible : vérifiez l\'adresse, le port et la connexion.';

  @override
  String get invalidResponse =>
      'La réponse du serveur n\'est pas une liste de flux Go2RTC valide.';

  @override
  String get noInternet => 'Aucune connexion réseau disponible.';

  @override
  String get webrtcFailed =>
      'Échec de la négociation WebRTC. Vérifiez que les points ICE du serveur sont accessibles.';

  @override
  String get snapshotFailed => 'La capture n\'a pas pu être enregistrée.';

  @override
  String get unknownError => 'Une erreur inattendue s\'est produite.';
}
