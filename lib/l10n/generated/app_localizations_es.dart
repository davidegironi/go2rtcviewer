// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Go2RTC Viewer';

  @override
  String get appDescription => 'Consulta las cámaras de tus servidores Go2RTC.';

  @override
  String get notOfficial =>
      'Proyecto independiente. No es una aplicación oficial de Go2RTC.';

  @override
  String get menuAccounts => 'Cuentas';

  @override
  String get menuSettings => 'Ajustes';

  @override
  String get menuAbout => 'Acerca de';

  @override
  String get menuOpen => 'Abrir menú de navegación';

  @override
  String get loginTitle => 'Conectar a Go2RTC';

  @override
  String get serverUrl => 'URL del servidor';

  @override
  String get serverUrlHint => 'http://192.168.1.100:1984';

  @override
  String get username => 'Usuario';

  @override
  String get usernameHint => 'Usuario de Go2RTC';

  @override
  String get password => 'Contraseña';

  @override
  String get passwordHint => 'Contraseña de Go2RTC';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get retry => 'Reintentar';

  @override
  String get chooseAccount => 'Elegir otra cuenta';

  @override
  String get restoreFailed =>
      'Error de conexión. Tus cuentas están guardadas; reintenta o elige otra cuenta.';

  @override
  String get camerasTitle => 'Cámaras';

  @override
  String get cameraFilter => 'Filtrar cámaras';

  @override
  String get noMatchingCameras => 'Ninguna cámara coincide con el filtro';

  @override
  String get accountsTitle => 'Cuentas';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get aboutTitle => 'Acerca de';

  @override
  String get selectAccount => 'Seleccionar';

  @override
  String get removeAccount => 'Eliminar';

  @override
  String get removeAccountConfirm =>
      '¿Realmente deseas eliminar esta cuenta? Las credenciales guardadas y todas las instantáneas asociadas se eliminarán. La configuración del servidor Go2RTC no se modificará.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get noAccounts => 'No hay cuentas configuradas';

  @override
  String get noStreams => 'No hay flujos disponibles';

  @override
  String get refresh => 'Actualizar';

  @override
  String get statusOk => 'Conectado';

  @override
  String get statusError => 'Error de conexión';

  @override
  String get statusLoading => 'Conectando...';

  @override
  String get statusNoConnection => 'Inaccesible';

  @override
  String get statusUnknown => 'Desconocido';

  @override
  String get streamLoading => 'Conectando con el flujo...';

  @override
  String get muteAudio => 'Silenciar audio';

  @override
  String get enableAudio => 'Activar audio';

  @override
  String get audioUnavailable => 'No hay audio compatible disponible';

  @override
  String get audioSaveFailed =>
      'No se pudo guardar la preferencia de audio. Inténtalo de nuevo.';

  @override
  String get streamError => 'No se puede mostrar este flujo';

  @override
  String get backToCameras => 'Volver a cámaras';

  @override
  String get retryStream => 'Reintentar conexión';

  @override
  String get noSnapshot => 'Todavía no hay instantánea';

  @override
  String cameraPosition(String stream, int position, int total) {
    return '$stream — $position / $total';
  }

  @override
  String get theme => 'Tema';

  @override
  String get cameraView => 'Vista de cámaras';

  @override
  String get cameraViewList => 'Lista';

  @override
  String get cameraViewSmallTiles => 'Mosaicos pequeños';

  @override
  String get cameraViewMediumTiles => 'Mosaicos medianos';

  @override
  String get cameraViewLargeTiles => 'Mosaicos grandes';

  @override
  String get themeSystem => 'Predeterminado del sistema';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeLight => 'Claro';

  @override
  String get aspectRatio => 'Relación de aspecto';

  @override
  String get aspectKeep => 'Mantener';

  @override
  String get aspectCover => 'Cubrir';

  @override
  String get aspectStretch => 'Estirar';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Predeterminado del sistema';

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
    return 'Versión $version';
  }

  @override
  String get license =>
      'La información de licencia está disponible en el repositorio del proyecto.';

  @override
  String get invalidUrl =>
      'URL del servidor no válida. Usa una dirección completa http:// o https://.';

  @override
  String get notLoggedIn =>
      'Error de autenticación: comprueba el usuario y la contraseña de Go2RTC.';

  @override
  String get serverNotReachable =>
      'Servidor inaccesible: comprueba la dirección, el puerto y la conexión.';

  @override
  String get invalidResponse =>
      'La respuesta del servidor no es una lista de flujos Go2RTC válida.';

  @override
  String get noInternet => 'No hay conexión de red disponible.';

  @override
  String get webrtcFailed =>
      'Error en la negociación WebRTC. Comprueba que los puntos ICE del servidor sean accesibles.';

  @override
  String get snapshotFailed => 'No se pudo guardar la instantánea.';

  @override
  String get unknownError => 'Se produjo un error inesperado.';
}
