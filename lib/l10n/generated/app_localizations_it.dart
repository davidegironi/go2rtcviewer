// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'go2rtc Viewer';

  @override
  String get appDescription =>
      'Visualizza le telecamere dei tuoi server go2rtc.';

  @override
  String get notOfficial =>
      'Progetto indipendente. Non è un\'applicazione ufficiale go2rtc.';

  @override
  String get menuAccounts => 'Account';

  @override
  String get menuSettings => 'Impostazioni';

  @override
  String get menuAbout => 'Informazioni';

  @override
  String get menuOpen => 'Apri menu di navigazione';

  @override
  String get loginTitle => 'Connetti a go2rtc';

  @override
  String get serverUrl => 'URL del server';

  @override
  String get serverUrlHint => 'http://192.168.1.100:1984';

  @override
  String get username => 'Nome utente';

  @override
  String get usernameHint => 'Nome utente go2rtc';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'Password go2rtc';

  @override
  String get signIn => 'Accedi';

  @override
  String get retry => 'Riprova';

  @override
  String get chooseAccount => 'Scegli un altro account';

  @override
  String get restoreFailed =>
      'Connessione non riuscita. Gli account sono salvati; riprova o scegli un altro account.';

  @override
  String get camerasTitle => 'Telecamere';

  @override
  String get cameraFilter => 'Filtra telecamere';

  @override
  String get noMatchingCameras => 'Nessuna telecamera corrisponde al filtro';

  @override
  String get accountsTitle => 'Account';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get aboutTitle => 'Informazioni';

  @override
  String get selectAccount => 'Seleziona';

  @override
  String get removeAccount => 'Rimuovi';

  @override
  String get removeAccountConfirm =>
      'Vuoi davvero rimuovere questo account? Le credenziali salvate e tutte le istantanee associate verranno eliminate. La configurazione del server go2rtc non verrà modificata.';

  @override
  String get cancel => 'Annulla';

  @override
  String get noAccounts => 'Nessun account configurato';

  @override
  String get noStreams => 'Nessun flusso disponibile';

  @override
  String get refresh => 'Aggiorna';

  @override
  String get statusOk => 'Connesso';

  @override
  String get statusError => 'Errore di connessione';

  @override
  String get statusLoading => 'Connessione...';

  @override
  String get statusNoConnection => 'Non raggiungibile';

  @override
  String get statusUnknown => 'Sconosciuto';

  @override
  String get streamLoading => 'Connessione al flusso...';

  @override
  String get muteAudio => 'Disattiva audio';

  @override
  String get enableAudio => 'Attiva audio';

  @override
  String get audioUnavailable => 'Nessun audio compatibile disponibile';

  @override
  String get audioSaveFailed =>
      'Impossibile salvare la preferenza audio. Riprova.';

  @override
  String get enterFullscreen => 'Entra a schermo intero';

  @override
  String get exitFullscreen => 'Esci da schermo intero';

  @override
  String get zoomFullscreenOnly =>
      'Lo zoom con il gesto di pizzicamento è disponibile solo a schermo intero.';

  @override
  String get streamError => 'Impossibile visualizzare questo flusso';

  @override
  String get backToCameras => 'Torna alle telecamere';

  @override
  String get retryStream => 'Riprova la connessione';

  @override
  String get noSnapshot => 'Nessuna istantanea';

  @override
  String cameraPosition(String stream, int position, int total) {
    return '$stream — $position / $total';
  }

  @override
  String get theme => 'Tema';

  @override
  String get cameraView => 'Vista telecamere';

  @override
  String get cameraViewList => 'Elenco';

  @override
  String get cameraViewSmallTiles => 'Riquadri piccoli';

  @override
  String get cameraViewMediumTiles => 'Riquadri medi';

  @override
  String get cameraViewLargeTiles => 'Riquadri grandi';

  @override
  String get themeSystem => 'Predefinito di sistema';

  @override
  String get themeDark => 'Scuro';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get aspectRatio => 'Proporzioni';

  @override
  String get aspectKeep => 'Mantieni';

  @override
  String get aspectCover => 'Riempi';

  @override
  String get aspectStretch => 'Allunga';

  @override
  String get language => 'Lingua';

  @override
  String get languageSystem => 'Predefinita del sistema';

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
    return 'Versione $version';
  }

  @override
  String get license =>
      'Informazioni sulla licenza disponibili nel repository del progetto.';

  @override
  String get invalidUrl =>
      'URL del server non valido. Usa un indirizzo completo http:// o https://.';

  @override
  String get notLoggedIn =>
      'Autenticazione non riuscita: controlla nome utente e password go2rtc.';

  @override
  String get serverNotReachable =>
      'Server non raggiungibile: controlla indirizzo, porta e connessione.';

  @override
  String get invalidResponse =>
      'La risposta del server non è un elenco di flussi go2rtc valido.';

  @override
  String get noInternet => 'Nessuna connessione di rete disponibile.';

  @override
  String get webrtcFailed =>
      'Negoziazione WebRTC non riuscita. Verifica che gli endpoint ICE del server siano raggiungibili.';

  @override
  String get snapshotFailed => 'Impossibile salvare l\'istantanea.';

  @override
  String get unknownError => 'Si è verificato un errore inaspettato.';
}
