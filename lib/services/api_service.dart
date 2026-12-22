import '../data/component_guides.dart';
import '../models/component_model.dart';

/// Akses data panduan komponen yang tersimpan di aplikasi.
/// Tidak ada server dan tidak ada data monitoring jarak jauh.
class ApiService {
  Future<List<Component>> fetchComponents() async {
    return componentGuides;
  }

  Future<Component?> getComponentById(String id) async {
    for (final component in componentGuides) {
      if (component.id == id) return component;
    }
    return null;
  }
}
