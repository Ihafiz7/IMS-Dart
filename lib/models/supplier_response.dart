class SupplierResponse {
  final List<Supplier> content;
  final Pageable pageable;
  final int totalElements;
  final int totalPages;
  final bool last;
  final int size;
  final int number;
  final Sort sort;
  final int numberOfElements;
  final bool first;
  final bool empty;

  SupplierResponse({
    required this.content,
    required this.pageable,
    required this.totalElements,
    required this.totalPages,
    required this.last,
    required this.size,
    required this.number,
    required this.sort,
    required this.numberOfElements,
    required this.first,
    required this.empty,
  });

  factory SupplierResponse.fromJson(Map<String, dynamic> json) {
    return SupplierResponse(
      content: (json['content'] as List)
          .map((item) => Supplier.fromJson(item))
          .toList(),
      pageable: Pageable.fromJson(json['pageable']),
      totalElements: json['totalElements'] as int,
      totalPages: json['totalPages'] as int,
      last: json['last'] as bool,
      size: json['size'] as int,
      number: json['number'] as int,
      sort: Sort.fromJson(json['sort']),
      numberOfElements: json['numberOfElements'] as int,
      first: json['first'] as bool,
      empty: json['empty'] as bool,
    );
  }
}

class Supplier {
  final int id;
  final String code;
  final String name;
  final String companyName;
  final String address;
  final String contactPerson;
  final String email;
  final String phone;
  final String mobilePhone;
  final String? faxNumber;
  final String? website;
  final String? taxId;
  final String? vatNumber;
  final String paymentTerms;
  final double creditLimit;
  final double currentBalance;
  final String currencyCode;
  final int leadTimeDays;
  final String? notes;
  final String status;
  final int? rating;
  final double reliabilityScore;
  final double onTimeDeliveryRate;
  final double qualityRating;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;

  Supplier({
    required this.id,
    required this.code,
    required this.name,
    required this.companyName,
    required this.address,
    required this.contactPerson,
    required this.email,
    required this.phone,
    required this.mobilePhone,
    this.faxNumber,
    this.website,
    this.taxId,
    this.vatNumber,
    required this.paymentTerms,
    required this.creditLimit,
    required this.currentBalance,
    required this.currencyCode,
    required this.leadTimeDays,
    this.notes,
    required this.status,
    this.rating,
    required this.reliabilityScore,
    required this.onTimeDeliveryRate,
    required this.qualityRating,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
  });

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: json['id'] as int,
      code: json['code'] as String,
      name: json['name'] as String,
      companyName: json['companyName'] as String,
      address: json['address'] as String,
      contactPerson: json['contactPerson'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      mobilePhone: json['mobilePhone'] as String,
      faxNumber: json['faxNumber'] as String?,
      website: json['website'] as String?,
      taxId: json['taxId'] as String?,
      vatNumber: json['vatNumber'] as String?,
      paymentTerms: json['paymentTerms'] as String,
      creditLimit: (json['creditLimit'] as num).toDouble(),
      currentBalance: (json['currentBalance'] as num).toDouble(),
      currencyCode: json['currencyCode'] as String,
      leadTimeDays: json['leadTimeDays'] as int,
      notes: json['notes'] as String?,
      status: json['status'] as String,
      rating: json['rating'] as int?,
      reliabilityScore: (json['reliabilityScore'] as num).toDouble(),
      onTimeDeliveryRate: (json['onTimeDeliveryRate'] as num).toDouble(),
      qualityRating: (json['qualityRating'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      deleted: json['deleted'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'companyName': companyName,
      'address': address,
      'contactPerson': contactPerson,
      'email': email,
      'phone': phone,
      'mobilePhone': mobilePhone,
      'faxNumber': faxNumber,
      'website': website,
      'taxId': taxId,
      'vatNumber': vatNumber,
      'paymentTerms': paymentTerms,
      'creditLimit': creditLimit,
      'currentBalance': currentBalance,
      'currencyCode': currencyCode,
      'leadTimeDays': leadTimeDays,
      'notes': notes,
      'status': status,
      'rating': rating,
      'reliabilityScore': reliabilityScore,
      'onTimeDeliveryRate': onTimeDeliveryRate,
      'qualityRating': qualityRating,
      'deleted': deleted,
    };
  }

  // Helper method to convert to create/update request
  SupplierCreateRequest toCreateRequest() {
    return SupplierCreateRequest(
      code: code,
      name: name,
      companyName: companyName,
      address: address,
      contactPerson: contactPerson,
      email: email,
      phone: phone,
      mobilePhone: mobilePhone,
      paymentTerms: paymentTerms,
      creditLimit: creditLimit,
      leadTimeDays: leadTimeDays,
      notes: notes,
    );
  }
}

class Sort {
  final bool empty;
  final bool sorted;
  final bool unsorted;

  Sort({
    required this.empty,
    required this.sorted,
    required this.unsorted,
  });

  factory Sort.fromJson(Map<String, dynamic> json) {
    return Sort(
      empty: json['empty'] as bool,
      sorted: json['sorted'] as bool,
      unsorted: json['unsorted'] as bool,
    );
  }
}

class Pageable {
  final int pageNumber;
  final int pageSize;
  final Sort sort;
  final int offset;
  final bool paged;
  final bool unpaged;

  Pageable({
    required this.pageNumber,
    required this.pageSize,
    required this.sort,
    required this.offset,
    required this.paged,
    required this.unpaged,
  });

  factory Pageable.fromJson(Map<String, dynamic> json) {
    return Pageable(
      pageNumber: json['pageNumber'] as int,
      pageSize: json['pageSize'] as int,
      sort: Sort.fromJson(json['sort']),
      offset: json['offset'] as int,
      paged: json['paged'] as bool,
      unpaged: json['unpaged'] as bool,
    );
  }
}

class SupplierCreateRequest {
  final String code;
  final String name;
  final String companyName;
  final String address;
  final String contactPerson;
  final String email;
  final String phone;
  final String mobilePhone;
  final String paymentTerms;
  final double creditLimit;
  final int leadTimeDays;
  final String? notes;

  SupplierCreateRequest({
    required this.code,
    required this.name,
    required this.companyName,
    required this.address,
    required this.contactPerson,
    required this.email,
    required this.phone,
    required this.mobilePhone,
    required this.paymentTerms,
    required this.creditLimit,
    required this.leadTimeDays,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'companyName': companyName,
      'address': address,
      'contactPerson': contactPerson,
      'email': email,
      'phone': phone,
      'mobilePhone': mobilePhone,
      'paymentTerms': paymentTerms,
      'creditLimit': creditLimit,
      'leadTimeDays': leadTimeDays,
      'notes': notes,
    };
  }
}