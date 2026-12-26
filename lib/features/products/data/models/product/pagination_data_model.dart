import '../../../domain/entities/product/pagination_meta_data.dart';

class PaginationMetaDataModel extends PaginationMetaData {
  const PaginationMetaDataModel({
    required int page,
    required super.pageSize,
    required super.total,
  }) : super(limit: (page - 1) * pageSize);

  factory PaginationMetaDataModel.fromJson(Map<String, dynamic> json) {
    final page = (json['page'] as num?)?.toInt() ?? 1;
    final size = (json['page_size'] as num?)?.toInt() ??
        (json['pageSize'] as num?)?.toInt() ?? 10;

    return PaginationMetaDataModel(
      page: page,
      pageSize: size,
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'page': pageSize > 0 ? (limit ~/ pageSize) + 1 : 1,
    'pageSize': pageSize,
    'total': total,
  };
}
