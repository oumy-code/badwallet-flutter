/// États d'un chargement asynchrone, comme décrit dans le sujet :
/// Loading → Loaded → Error.
enum ViewStatus { idle, loading, loaded, error }

extension ViewStatusX on ViewStatus {
  bool get isLoading => this == ViewStatus.loading;
  bool get isError => this == ViewStatus.error;
  bool get isLoaded => this == ViewStatus.loaded;
}
