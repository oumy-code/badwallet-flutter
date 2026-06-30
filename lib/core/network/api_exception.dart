/// Exception métier renvoyée par la couche réseau, avec un message
/// affichable directement à l'utilisateur.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  /// Construit un message convivial à partir d'un code HTTP.
  factory ApiException.fromStatus(int status, [String? body]) {
    switch (status) {
      case 400:
        return ApiException(
          _extract(body) ?? 'Requête invalide. Vérifiez les informations saisies.',
          statusCode: status,
        );
      case 404:
        return ApiException(
          _extract(body) ?? 'Ressource introuvable. Numéro inexistant ?',
          statusCode: status,
        );
      case 500:
        return ApiException(
          _extract(body) ?? 'Erreur du serveur. Réessayez plus tard.',
          statusCode: status,
        );
      default:
        return ApiException(
          _extract(body) ?? 'Une erreur est survenue (code $status).',
          statusCode: status,
        );
    }
  }

  /// Tente d'extraire un message lisible du corps d'erreur Spring Boot.
  static String? _extract(String? body) {
    if (body == null || body.isEmpty) return null;
    final match = RegExp(r'"message"\s*:\s*"([^"]+)"').firstMatch(body);
    return match?.group(1);
  }

  @override
  String toString() => message;
}
