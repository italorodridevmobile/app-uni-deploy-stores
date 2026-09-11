class TicketModel {
  int? id;
  String? name;
  String date;
  String? userIdentify;
  String? sector;
  String? type; 
  String? status; 
  String? userId;
  String? doc;
  bool? integrationRM;

  DataModel oldContact;
  DataModel newContact;
  AddressModel oldAddress;
  AddressModel newAddress;

  TicketModel({
    this.id,
    this.name,
    required this.date,
    this.userIdentify,
    this.sector,
    this.type,
    this.status,
    this.userId,
    this.doc,
    required this.oldContact,
    required this.newContact,
    required this.oldAddress,
    required this.newAddress,
    this.integrationRM,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      id: json['id'],
      name: json['name'],
      date: json['date'],
      userIdentify: json['userIdentify'],
      sector: json['sector'],
      type: json['type'],
      status: json['status'],
      userId: json['userId'],
      doc: json['doc'] ?? '',
      integrationRM: json['integrationRM'] ?? false,
      oldContact: DataModel.fromJson(json['oldContact']),
      newContact: DataModel.fromJson(json['newContact']),
      oldAddress: AddressModel.fromJson(json['oldAddress']),
      newAddress: AddressModel.fromJson(json['newAddress']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'date': date,
      'userIdentify': userIdentify,
      'sector': sector,
      'type': type,
      'status': status,
      'userId': userId,
      'doc': doc,
      'integrationRM': integrationRM,
      'oldContact': oldContact.toJson(),
      'newContact': newContact.toJson(),
      'oldAddress': oldAddress.toJson(),
      'newAddress': newAddress.toJson(),
    };
  }
}

class DataModel {
  String photo;
  String phone;
  String email;

  DataModel({
    required this.photo,
    required this.phone,
    required this.email,
  });

  factory DataModel.fromJson(Map<String, dynamic> json) {
    return DataModel(
      photo: json['photo'],
      phone: json['phone'],
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'photo': photo,
      'phone': phone,
      'email': email,
    };
  }
}

class AddressModel {
  String state;
  String city;
  String street;
  String number;
  String complement;
  String district;
  String zipCode;

  AddressModel({
    required this.state,
    required this.city,
    required this.street,
    required this.number,
    required this.complement,
    required this.district,
    required this.zipCode,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      state: json['state'],
      city: json['city'],
      street: json['street'],
      number: json['number'],
      district: json['district'],
      complement: json['complement'],
      zipCode: json['zipCode'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'state': state,
      'city': city,
      'street': street,
      'number': number,
      'complement': complement,
      'district': district,
      'zipCode': zipCode,
    };
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'state': state,
      'city': city,
      'street': street,
      'number': number,
      'complement': complement,
      'district': district,
      'zipCode': zipCode,
    };
  }

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      state: map['state'] as String,
      city: map['city'] as String,
      street: map['street'] as String,
      number: map['number'] as String,
      complement: map['complement'] as String,
      district: map['district'] as String,
      zipCode: map['zipCode'] as String,
    );
  }

  AddressModel copyWith({
    String? state,
    String? city,
    String? street,
    String? number,
    String? complement,
    String? district,
    String? zipCode,
  }) {
    return AddressModel(
      state: state ?? this.state,
      city: city ?? this.city,
      street: street ?? this.street,
      number: number ?? this.number,
      complement: complement ?? this.complement,
      district: district ?? this.district,
      zipCode: zipCode ?? this.zipCode,
    );
  }
}
