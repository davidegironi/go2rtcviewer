// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'go2rtc Viewer';

  @override
  String get appDescription => 'Просмотр камер на ваших серверах go2rtc.';

  @override
  String get notOfficial =>
      'Независимый проект. Не является официальным приложением go2rtc.';

  @override
  String get menuAccounts => 'Учётные записи';

  @override
  String get menuSettings => 'Настройки';

  @override
  String get menuAbout => 'О приложении';

  @override
  String get menuOpen => 'Открыть меню навигации';

  @override
  String get loginTitle => 'Подключение к go2rtc';

  @override
  String get serverUrl => 'URL сервера';

  @override
  String get serverUrlHint => 'http://192.168.1.100:1984';

  @override
  String get username => 'Имя пользователя';

  @override
  String get usernameHint => 'Имя пользователя go2rtc';

  @override
  String get password => 'Пароль';

  @override
  String get passwordHint => 'Пароль go2rtc';

  @override
  String get signIn => 'Войти';

  @override
  String get retry => 'Повторить';

  @override
  String get chooseAccount => 'Выбрать другую учётную запись';

  @override
  String get restoreFailed =>
      'Не удалось подключиться. Ваши учётные записи сохранены: повторите попытку или выберите другую.';

  @override
  String get camerasTitle => 'Камеры';

  @override
  String get cameraFilter => 'Фильтр камер';

  @override
  String get noMatchingCameras => 'Нет камер, соответствующих фильтру';

  @override
  String get accountsTitle => 'Учётные записи';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get aboutTitle => 'О приложении';

  @override
  String get selectAccount => 'Выбрать';

  @override
  String get removeAccount => 'Удалить';

  @override
  String get removeAccountConfirm =>
      'Вы действительно хотите удалить эту учётную запись? Сохранённые учётные данные и все связанные снимки будут удалены. Конфигурация сервера go2rtc не изменится.';

  @override
  String get cancel => 'Отмена';

  @override
  String get noAccounts => 'Нет настроенных учётных записей';

  @override
  String get noStreams => 'Нет доступных потоков';

  @override
  String get refresh => 'Обновить';

  @override
  String get statusOk => 'Подключено';

  @override
  String get statusError => 'Ошибка подключения';

  @override
  String get statusLoading => 'Подключение...';

  @override
  String get statusNoConnection => 'Недоступен';

  @override
  String get statusUnknown => 'Неизвестно';

  @override
  String get streamLoading => 'Подключение к потоку...';

  @override
  String get muteAudio => 'Выключить звук';

  @override
  String get enableAudio => 'Включить звук';

  @override
  String get audioUnavailable => 'Совместимый звук недоступен';

  @override
  String get audioSaveFailed =>
      'Не удалось сохранить настройку звука. Повторите попытку.';

  @override
  String get enterFullscreen => 'Перейти в полноэкранный режим';

  @override
  String get exitFullscreen => 'Выйти из полноэкранного режима';

  @override
  String get zoomFullscreenOnly =>
      'Масштабирование жестом доступно только в полноэкранном режиме.';

  @override
  String get streamError => 'Не удалось показать этот поток';

  @override
  String get backToCameras => 'К камерам';

  @override
  String get retryStream => 'Повторить подключение';

  @override
  String get noSnapshot => 'Снимок пока отсутствует';

  @override
  String cameraPosition(String stream, int position, int total) {
    return '$stream — $position / $total';
  }

  @override
  String get theme => 'Тема';

  @override
  String get cameraView => 'Вид камер';

  @override
  String get cameraViewList => 'Список';

  @override
  String get cameraViewSmallTiles => 'Мелкие плитки';

  @override
  String get cameraViewMediumTiles => 'Средние плитки';

  @override
  String get cameraViewLargeTiles => 'Крупные плитки';

  @override
  String get themeSystem => 'Как в системе';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get aspectRatio => 'Соотношение сторон';

  @override
  String get aspectKeep => 'Сохранять';

  @override
  String get aspectCover => 'Заполнять';

  @override
  String get aspectStretch => 'Растягивать';

  @override
  String get language => 'Язык';

  @override
  String get languageSystem => 'Язык системы';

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
    return 'Версия $version';
  }

  @override
  String get license => 'Информация о лицензии доступна в репозитории проекта.';

  @override
  String get invalidUrl =>
      'Некорректный URL сервера. Укажите полный адрес http:// или https://.';

  @override
  String get notLoggedIn =>
      'Ошибка аутентификации: проверьте имя пользователя и пароль go2rtc.';

  @override
  String get serverNotReachable =>
      'Сервер недоступен: проверьте адрес, порт и соединение.';

  @override
  String get invalidResponse =>
      'Ответ сервера не является корректным списком потоков go2rtc.';

  @override
  String get noInternet => 'Нет сетевого соединения.';

  @override
  String get webrtcFailed =>
      'Не удалось установить WebRTC-соединение. Проверьте доступность ICE-адресов сервера.';

  @override
  String get snapshotFailed => 'Не удалось сохранить снимок.';

  @override
  String get unknownError => 'Произошла непредвиденная ошибка.';
}
