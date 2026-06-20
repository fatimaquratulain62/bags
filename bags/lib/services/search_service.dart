import '../models/product_model.dart';
import 'firestore_service.dart';

class SearchService {
  final FirestoreService _firestoreService = FirestoreService();

  Future<List<ProductModel>> search(String query, {int limit = 20}) async {
    return _firestoreService.searchProducts(query, limit: limit);
  }

  Future<List<String>> getAutocompleteSuggestions(String query, {int limit = 5}) async {
    final results = await _firestoreService.searchProducts(query, limit: limit);
    return results.map((p) => p.name).toList();
  }
}
