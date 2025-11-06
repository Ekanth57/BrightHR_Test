// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Tarea Técnica';

  @override
  String get tabPosts => 'Publicaciones';

  @override
  String get tabFavorites => 'Favoritos';

  @override
  String get tabSaved => 'Guardados';

  @override
  String get tabProfile => 'Perfil';

  @override
  String get postsTitle => 'Publicaciones';

  @override
  String get refreshPosts => 'Actualizar publicaciones';

  @override
  String get errorSomethingWrong => '¡Ups! Algo salió mal';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get noPostsFound => 'No se encontraron publicaciones';

  @override
  String get pullToRefresh =>
      'Desliza hacia abajo para actualizar e intentar de nuevo';

  @override
  String userLabel(int userId) {
    return 'Usuario $userId';
  }

  @override
  String postNumber(int postId) {
    return 'Publicación #$postId';
  }

  @override
  String get savedPostsTitle => 'Publicaciones Guardadas';

  @override
  String get refreshSavedPosts => 'Actualizar publicaciones guardadas';

  @override
  String get noSavedPosts => 'Sin Publicaciones Guardadas';

  @override
  String get noSavedPostsDescription =>
      'Comienza a guardar publicaciones para lectura sin conexión tocando el ícono de marcador en cualquier publicación.';

  @override
  String get browsePosts => 'Explorar Publicaciones';

  @override
  String get errorLoadingSavedPosts =>
      'Error al Cargar Publicaciones Guardadas';

  @override
  String get saved => 'Guardado';

  @override
  String get save => 'Guardar';

  @override
  String get postSavedOffline =>
      'Publicación guardada para lectura sin conexión';

  @override
  String get postRemovedFromSaved => 'Publicación eliminada de guardados';

  @override
  String get sharePost => 'Compartir publicación';

  @override
  String get moreOptions => 'Más opciones';

  @override
  String get like => 'Me gusta';

  @override
  String get share => 'Compartir';

  @override
  String get comments => 'Comentarios';

  @override
  String get loadComments => 'Cargar Comentarios';

  @override
  String get featureComingSoon => '¡Próximamente!';

  @override
  String get featureUnderDevelopment =>
      'Esta función está en desarrollo y estará disponible en una actualización futura.';

  @override
  String get notifyMe => 'Notificarme';

  @override
  String get availableOffline => 'Disponible sin conexión';

  @override
  String get savePost => 'Guardar publicación';

  @override
  String get unsavePost => 'Desguardar publicación';
}
