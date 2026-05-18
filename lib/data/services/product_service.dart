import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../mock_data.dart';
class ProductService {
  final _db = FirebaseFirestore.instance;
  final String collection = "products";
  /// CREATE
  Future<void> create(ProductModel model) async {
    final docRef = _db.collection(collection).doc(); // tự generate id
    final newModel = ProductModel(
      id: docRef.id,
      title: model.title,

      lowerTitle: model.lowerTitle,
      description: model.description,
      sku: model.sku,
      price: model.price,
      salePrice: model.salePrice,
      thumbnail: model.thumbnail,
      images: model.images,
      productType: model.productType,
      stock: model.stock,
      isOutOfStock: model.isOutOfStock,
      soldQuantity: model.soldQuantity,
      brandId: model.brandId,
      categoryIds: model.categoryIds,
      tags: model.tags,
      attributes: model.attributes,
      variations: model.variations,
      isRecommended: model.isRecommended,
      isFeatured: model.isFeatured,
      isActive: model.isActive,
      isDraft: model.isDraft,
      isDeleted: model.isDeleted,
      onSale: model.onSale,
      saleStartDate: model.saleStartDate,
      saleEndDate: model.saleEndDate,
      views: model.views,
      rating: model.rating,
      ratingCount: model.ratingCount,
      reviewsCount: model.reviewsCount,
      fiveStarCount: model.fiveStarCount,
      fourStarCount: model.fourStarCount,
      threeStarCount: model.threeStarCount,
      twoStarCount: model.twoStarCount,
      oneStarCount: model.oneStarCount,
      likes: model.likes,
      createdBy: model.createdBy,
      updatedBy: model.updatedBy,
      createdAt: model.createdAt,
      updatedAt: model.updatedAt,
    );
    await docRef.set(newModel.toMap());
  }
  /// UPDATE
  Future<void> update(ProductModel model) async {
    await _db.collection(collection).doc(model.id).update(model.toMap());
  }
  /// GET ALL
  Stream<List<ProductModel>> getAll() {
    return Stream.value(MockData.mockProducts);
  }
  /// GET ACTIVE PRODUCTS
  Stream<List<ProductModel>> getActiveProducts() {
    return Stream.value(
      MockData.mockProducts.where((p) => p.isActive && !p.isDeleted).toList(),
    );
  }
  /// POPULAR PRODUCTS
  Stream<List<ProductModel>> getPopularProducts() {
    final sorted = List<ProductModel>.from(MockData.mockProducts);
    sorted.sort((a, b) => b.soldQuantity.compareTo(a.soldQuantity));
    return Stream.value(sorted.take(10).toList());
  }
  /// FEATURED PRODUCTS
  Stream<List<ProductModel>> getFeaturedProducts() {
    return Stream.value(
      MockData.mockProducts.where((p) => p.isFeatured && p.isActive).toList(),
    );
  }
  /// DELETE (soft delete)
  Future<void> softDelete(String id) async {
    await _db.collection(collection).doc(id).update({
      "isDeleted": true,
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }
  /// HARD DELETE
  Future<void> delete(String id) async {
    await _db.collection(collection).doc(id).delete();
  }
}
