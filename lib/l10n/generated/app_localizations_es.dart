// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Desktop Control';

  @override
  String get hostStarting => 'Iniciando…';

  @override
  String get pairDevice => 'Emparejar un teléfono';

  @override
  String pairingInstructions(int minutes) {
    return 'Abre Desktop Control en el teléfono y escanea este código. Sirve una sola vez y caduca en $minutes minutos.';
  }

  @override
  String get copyPairingLink => 'Copiar enlace';

  @override
  String get pairingLinkCopied => 'Enlace copiado';

  @override
  String get cancel => 'Cancelar';

  @override
  String get pairedDevices => 'Teléfonos emparejados';

  @override
  String get noPairedDevices => 'Aún no hay ningún teléfono emparejado.';

  @override
  String get deviceConnected => 'Conectado';

  @override
  String get deviceDisconnected => 'Sin conexión';

  @override
  String get revokeDevice => 'Quitar acceso';

  @override
  String get retry => 'Reintentar';

  @override
  String get scanInstructions =>
      'En el ordenador, abre Desktop Control, elige «Emparejar un teléfono» y escanea el código.';

  @override
  String get cameraUnavailable =>
      'La cámara no está disponible. Permite su uso o pega el enlace.';

  @override
  String get pairingLink => 'Enlace de emparejamiento';

  @override
  String get pairWithLink => 'Emparejar con enlace';

  @override
  String get pairingInProgress => 'Emparejando…';

  @override
  String get connecting => 'Conectando…';

  @override
  String get volume => 'Volumen';

  @override
  String volumeLevel(int level) {
    return '$level %';
  }

  @override
  String get mute => 'Silenciar';

  @override
  String get unmute => 'Activar sonido';

  @override
  String get textToType => 'Escribir en el ordenador';

  @override
  String get sendText => 'Escribir';

  @override
  String get forgetHost => 'Desemparejar este ordenador';

  @override
  String get errorVolumeUnavailable =>
      'Ahora no se puede controlar el volumen del ordenador.';

  @override
  String get errorTextInputUnavailable =>
      'Ahora el ordenador no puede recibir texto. En Linux, acepta la petición de escritorio remoto en su pantalla y reintenta; en Windows, la ventana activa no debe ejecutarse como administrador.';

  @override
  String get errorInvalidCommand =>
      'El texto está vacío, es demasiado largo o tiene caracteres que no se pueden escribir.';

  @override
  String get errorUnauthorized =>
      'Este teléfono ya no tiene acceso. Vuelve a emparejarlo.';

  @override
  String get errorPairingRejected =>
      'El código caducó o ya se usó. Genera otro en el ordenador.';

  @override
  String get errorInvalidPairingLink => 'Ese código no es de Desktop Control.';

  @override
  String get errorNetworkUnavailable =>
      'El ordenador no está conectado a ninguna red.';

  @override
  String get errorHostUnreachable =>
      'El ordenador no respondió. Comprueba que Desktop Control esté abierto, que ambos estén en la misma red y que el cortafuegos lo permita.';

  @override
  String get errorHostIdentityMismatch =>
      'El ordenador que respondió no es el que emparejaste. Se bloqueó la conexión.';

  @override
  String get errorNotConnected => 'Se perdió la conexión con el ordenador.';

  @override
  String get errorServerStartFailed =>
      'Desktop Control no pudo iniciarse. Puede que ya haya otra copia abierta.';

  @override
  String get errorSecureStorageUnavailable =>
      'El almacén seguro del sistema no está disponible. Desbloquea el llavero y reintenta.';

  @override
  String get errorStoredDataDamaged =>
      'Los datos guardados están dañados. No se borró nada. Para empezar de cero, elimina los datos de Desktop Control del almacén seguro del sistema y vuelve a emparejar.';

  @override
  String get errorUnexpected =>
      'No se pudo completar la operación. Inténtalo de nuevo.';

  @override
  String get hostStopped =>
      'El servidor está detenido. Ningún teléfono puede conectarse.';

  @override
  String get serverStatus => 'Servidor';

  @override
  String get serverRunning => 'En marcha';

  @override
  String get startServer => 'Iniciar servidor';

  @override
  String get stopServer => 'Detener servidor';

  @override
  String get computerName => 'Ordenador';

  @override
  String get networkAddresses => 'Dirección';

  @override
  String get noNetworkAddress => 'Sin conexión de red';

  @override
  String get security => 'Seguridad';

  @override
  String get certificateFingerprint => 'Huella del certificado';

  @override
  String get fingerprintExplanation =>
      'Todo el tráfico va cifrado. El teléfono muestra esta misma huella en su configuración.';

  @override
  String get openSettings => 'Configuración';

  @override
  String get forgetHostExplanation =>
      'Para controlar otro ordenador, desempareja antes este.';

  @override
  String get mouse => 'Mouse';

  @override
  String get touchpadHint =>
      'Desliza para mover el cursor. Toca para hacer clic.';

  @override
  String get leftClick => 'Clic izquierdo';

  @override
  String get middleClick => 'Clic central';

  @override
  String get rightClick => 'Clic derecho';

  @override
  String get errorPointerUnavailable =>
      'Ahora no se puede controlar el cursor del ordenador. En Linux, acepta la petición de escritorio remoto en su pantalla y reintenta; en Windows, la ventana activa no debe ejecutarse como administrador.';

  @override
  String get scrollWheel => 'Rueda del mouse';

  @override
  String percentage(int percentage) {
    return '$percentage %';
  }

  @override
  String get pointerSensitivity => 'Sensibilidad';

  @override
  String get pointerSensitivityDescription =>
      'Cuánto se mueve el cursor con el mismo movimiento del dedo.';

  @override
  String get pointerAcceleration => 'Aceleración';

  @override
  String get pointerAccelerationDescription =>
      'Cuánto más avanza al mover el dedo rápido. Con 0 % la velocidad no influye.';

  @override
  String get media => 'Multimedia';

  @override
  String get keyboard => 'Teclado';

  @override
  String get previousTrack => 'Anterior';

  @override
  String get playPause => 'Reproducir o pausar';

  @override
  String get nextTrack => 'Siguiente';

  @override
  String get keys => 'Teclas';

  @override
  String get modifiersHint =>
      'Para combinar, toca una de estas y luego otra tecla.';

  @override
  String heldModifiers(String modifiers) {
    return '$modifiers + …';
  }

  @override
  String get pressAlone => 'Pulsar sola';

  @override
  String get commonKeys => 'Comunes';

  @override
  String get characterKeys => 'A–Z 0–9';

  @override
  String get functionKeys => 'F1–F12';

  @override
  String get modifierControl => 'Ctrl';

  @override
  String get modifierAlt => 'Alt';

  @override
  String get modifierShift => 'Shift';

  @override
  String get modifierMeta => 'Super';

  @override
  String get keyEscape => 'Esc';

  @override
  String get keyTab => 'Tab';

  @override
  String get keyEnter => 'Enter';

  @override
  String get keySpace => 'Espacio';

  @override
  String get keyBackspace => 'Borrar';

  @override
  String get keyInsert => 'Insert';

  @override
  String get keyDelete => 'Supr';

  @override
  String get keyHome => 'Inicio';

  @override
  String get keyEnd => 'Fin';

  @override
  String get keyPageUp => 'RePág';

  @override
  String get keyPageDown => 'AvPág';

  @override
  String get keyArrowUp => 'Flecha arriba';

  @override
  String get keyArrowDown => 'Flecha abajo';

  @override
  String get keyArrowLeft => 'Flecha izquierda';

  @override
  String get keyArrowRight => 'Flecha derecha';

  @override
  String get keyPrintScreen => 'ImpPant';

  @override
  String get errorKeyboardUnavailable =>
      'Ahora el ordenador no puede recibir esa tecla. En Linux, acepta la petición de escritorio remoto en su pantalla y reintenta; en Windows, la ventana activa no debe ejecutarse como administrador.';

  @override
  String revokeDeviceQuestion(String name) {
    return '¿Quitar el acceso a $name?';
  }

  @override
  String get revokeDeviceWarning =>
      'Se desconectará ahora mismo. Para volver a usarlo tendrás que emparejarlo otra vez.';

  @override
  String forgetHostQuestion(String name) {
    return '¿Desemparejar $name?';
  }

  @override
  String get forgetHostWarning =>
      'Para volver a controlarlo tendrás que escanear otro código en el ordenador.';

  @override
  String get forgetHostAction => 'Desemparejar';

  @override
  String get browser => 'Navegador';

  @override
  String get addressOrSearch => 'Buscar o ir a una página';

  @override
  String get openInNewTab => 'Abrir en una pestaña nueva';

  @override
  String get browserBack => 'Atrás';

  @override
  String get browserForward => 'Adelante';

  @override
  String get browserReload => 'Recargar';

  @override
  String get tabs => 'Pestañas';

  @override
  String get previousTab => 'Anterior';

  @override
  String get nextTab => 'Siguiente';

  @override
  String get newTab => 'Nueva';

  @override
  String get closeTab => 'Cerrar';

  @override
  String get reopenTab => 'Reabrir';

  @override
  String get zoomOut => 'Alejar';

  @override
  String get resetZoom => '100 %';

  @override
  String get zoomIn => 'Acercar';

  @override
  String get fullScreen => 'Completa';

  @override
  String get errorBrowserUnavailable =>
      'No se encontró ningún navegador abierto. Ve a una página para abrir el navegador predeterminado del ordenador. En GNOME, los demás controles del navegador necesitan la extensión de Desktop Control.';

  @override
  String get volumeDown => 'Bajar volumen';

  @override
  String get volumeUp => 'Subir volumen';

  @override
  String get anyPlayer => 'General';

  @override
  String get youtube => 'YouTube';

  @override
  String get netflix => 'Netflix';

  @override
  String get rewind => 'Retroceder 10 segundos';

  @override
  String get fastForward => 'Avanzar 10 segundos';

  @override
  String get skipIntro => 'Saltar intro';

  @override
  String get captions => 'Subtítulos';

  @override
  String get slower => 'Más lento';

  @override
  String get faster => 'Más rápido';

  @override
  String openSite(String site) {
    return 'Abrir $site';
  }

  @override
  String get errorVideoSiteUnavailable =>
      'Ningún navegador está mostrando esa página. Ábrela, o ve a su pestaña en el ordenador.';

  @override
  String get serverStopped => 'Detenido';

  @override
  String get openApp => 'Abrir Desktop Control';

  @override
  String get quitApp => 'Cerrar servidor y salir';
}
