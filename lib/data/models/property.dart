class Property {
  final String id; // يتوافق مع '_id' في الـ API//////////////////////
  final String description; // هذا الحقل سيمثل 'description' في الـ API (العنوان/الوصف الرئيسي)
  final String location;
  // final String unit; // الوحدة (للجميع)
  // final String? group; // الجروب (للمسؤول فقط - قد يكون null)
  // final String? building; // المبنى (للمسؤول فقط - قد يكون null)
  final double price;
  final double totalPrice;
  final double paidPrice;
  final double overPrice;
  // 'total', 'paid', 'over' للبيع / 'monthly', 'yearly' للإيجار
  final String typeOfProcess; // 'sale' or 'rent' - يتوافق مع 'typeOfProcess' في الـ API
  final String detailsOfProcess; // 'sale' or 'rent' - يتوافق مع 'typeOfProcess' في الـ API
  final String category; // 'apartment', 'villa', etc. - يتوافق مع 'category' في الـ API
  final int numOfBedrooms; // يتوافق مع 'numOfBedrooms' في الـ API
  final int numOfBathrooms;// يتوافق مع 'numOfBathrooms' في الـ API
  final int floor;//

  final double landArea; // مساحة الأرض (للڤيلا - قد تكون 0)
  final double buildingArea; // مساحة المباني (للڤيلا - قد تكون 0)
  final double area; // المساحة (لغير الڤيلا - قد تكون 0)
  final String city;
  // final DateTime date; // تاريخ الإضافة - يتوافق مع 'createdAt' في الـ API
  final String mobileNumber; // رقم الهاتف - يتوافق مع 'mobileNumber' في الـ API
  // final String whatsapp; // نفترض أن الواتساب هو نفس رقم الهاتف من 'mobileNumber'
  final String? ownerNumber; // رقم المالك (للمسؤول فقط - قد يكون null)
  final String? secondOwnerNumber; // رقم المالك (للمسؤول فقط - قد يكون null)
  // final String? codeOfProperty; // كود العقار (للمسؤول فقط - قد يكون null)
  final String region; // المنطقة (مثل التجمع الأول، إلخ)
  final String unit; // المنطقة (مثل التجمع الأول، إلخ)
  final List<String> photos; // صور العقار (URLs)

  bool isFav;

  // حالة المفضلة (ليست جزءاً من الـ API، للـ UI فقط)
  // int sharedCount; // عدد المشاركات (ليست جزءاً من الـ API، للـ UI فقط)

  Property({
    required this.id,
    required this.description, // هذا الحقل يمثل 'description' في الـ API
    required this.location,
    // required this.unit,
    // this.group, // nullable
    // this.building, // nullable
    required this.price,
    required this.totalPrice,
    required this.paidPrice,
    required this.overPrice,


    required this.typeOfProcess, // 'sale' or 'rent'
    required this.detailsOfProcess, // 'sale' or 'rent'
    required this.category, // 'apartment', 'villa', etc.
    required this.numOfBedrooms,
    required this.numOfBathrooms,
    required this.floor,
    required this.landArea,
    required this.buildingArea,
    required this.area,
    required this.city,
    required this.unit,
    // required this.date,
    required this.mobileNumber, // رقم الهاتف
    // required this.whatsapp, // رابط الواتساب
    this.ownerNumber, // nullable
    this.secondOwnerNumber, // nullable
    required this.region, // المنطقة
    required this.photos,
    this.isFav = false,
    // this.sharedCount = 0,
  });

  // Factory constructor لتحويل JSON من الـ API إلى Property object
  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['_id'] as String,
      description: json['description'] as String? ?? '', // الـ API يستخدم 'description' كعنوان/وصف رئيسي
      location: json['location'] as String? ?? '', // تم إضافة ?? ''
      // unit: json['unit'] as String? ?? '', // قد لا تكون موجودة دائماً
      // group: json['group'] as String?,
      // building: json['building'] as String?,
      // تحويل 'price' من أي نوع (بما في ذلك String) إلى double
      price: double.tryParse(json['price']?.toString() ?? '0.0') ?? 0.0,
      totalPrice: double.tryParse(json['totalPrice']?.toString() ?? '0.0') ?? 0.0,
      paidPrice: double.tryParse(json['paidPrice']?.toString() ?? '0.0') ?? 0.0,
      overPrice: double.tryParse(json['overPrice']?.toString() ?? '0.0') ?? 0.0,
      typeOfProcess: json['typeOfProcess'] as String? ?? '', // 'sale' or 'rent'
      detailsOfProcess: json['detailsOfProcess'] as String? ?? '', // 'sale' or 'rent'
      category: json['category'] as String? ?? '', // 'apartment', 'villa', etc.
      // تحويل 'numOfBedrooms' من أي نوع (بما في ذلك String) إلى int
      numOfBedrooms: int.tryParse(json['numOfBedrooms']?.toString() ?? '0') ?? 0,
      // تحويل 'numOfBathrooms' من أي نوع (بما في ذلك String) إلى int
      numOfBathrooms: int.tryParse(json['numOfBathrooms']?.toString() ?? '0') ?? 0,
      floor: int.tryParse(json['floor']?.toString() ?? '0') ?? 0,
      // تحويل 'landArea' من أي نوع (بما في ذلك String) إلى double
      landArea: double.tryParse(json['landArea']?.toString() ?? '0.0') ?? 0.0,
      // تحويل 'buildingArea' من أي نوع (بما في ذلك String) إلى double
      buildingArea: double.tryParse(json['buildingArea']?.toString() ?? '0.0') ?? 0.0,
      // تحويل 'area' من أي نوع (بما في ذلك String) إلى double
      area: double.tryParse(json['area']?.toString() ?? '0.0') ?? 0.0,
      city: json['city'] as String? ?? '', // تم إضافة ?? ''
      unit: json['unit'] as String? ?? '', // تم إضافة ?? ''
      // date: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(), // استخدام tryParse و DateTime.now() كقيمة افتراضية
      mobileNumber: json['mobileNumber'] as String? ?? '', // رقم الهاتف من الـ API - تم إضافة ?? ''
      // whatsapp: json['mobileNumber'] as String? ?? '', // نفترض أن الواتساب هو نفس رقم الهاتف - تم إضافة ?? ''
      ownerNumber: json['ownerNumber'] as String?,
      secondOwnerNumber: json['secondOwnerNumber'] as String?,
      // codeOfProperty: json['codeOfProperty'] as String?,
      region: json['region'] as String? ?? '', // المنطقة - تم إضافة ?? ''
      photos: List<String>.from(json['photos'] as List? ?? []), // قائمة الصور
      // isFav و sharedCount لا تأتيان من الـ API، لذا نتركهما بقيمهما الافتراضية
    );
  }

  // دالة لتحويل Property object إلى JSON (لإرسال البيانات للـ API)
  Map<String, dynamic> toJson() {
    return {
      // عند الإرسال للـ API، حقل 'description' في الـ API سيأخذ قيمة 'title' من الـ Property كلاس
      'description': description,
      'location': location,
      'unit': unit,
      'floor': floor,
      // 'building': building,
      'price': price,
      'totalPrice': totalPrice,
      'paidPrice': paidPrice,
      'overPrice': overPrice,

      'typeOfProcess': typeOfProcess, // يتوافق مع 'type' في الكلاس
      'detailsOfProcess': detailsOfProcess, // يتوافق مع 'type' في الكلاس
      'category': category, // يتوافق مع 'propertyType' في الكلاس
      'numOfBedrooms': numOfBedrooms, // يتوافق مع 'bedrooms' في الكلاس
      'numOfBathrooms': numOfBathrooms, // يتوافق مع 'bathrooms' في الكلاس
      'landArea': landArea,
      'buildingArea': buildingArea,
      'area': area,
      'city': city,
      'mobileNumber': mobileNumber, // يتوافق مع 'phone' في الكلاس
      'ownerNumber': ownerNumber,
      'secondOwnerNumber': secondOwnerNumber,

      'region': region,
      'photos': photos,

      // 'photos' لا يتم إرسالها هنا مباشرة في الـ JSON لأنها تُرسل كـ MultipartFile
      // createdAt, _id, isFav, sharedCount لا يتم إرسالهم عند الإضافة/التحديث (يتم التعامل معهم بواسطة الـ API أو يتم حسابهم محلياً)
    };
  }
}
