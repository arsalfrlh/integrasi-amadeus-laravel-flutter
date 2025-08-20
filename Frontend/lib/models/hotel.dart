class Hotel {
  final String hotelID;
  final String nameHotel;
  final String cityName;
  final String address;
  final String postalCode;
  final int? rating;
  dynamic total;
  String? offerID;
  String? namaKasur;
  String? detailKasur;

  Hotel({required this.hotelID, required this.nameHotel, required this.cityName, required this.address, required this.postalCode, this.rating, this.total, this.offerID, this.namaKasur, this.detailKasur});
  factory Hotel.fromJson(Map<String, dynamic> json){
    return Hotel(
      hotelID: json['hotelId'],
      nameHotel: json['name'],
      cityName: json['address']['cityName'],
      address: json['address']['lines'][0],
      postalCode: json['address']['postalCode'],
      rating: json['rating'] ?? 0,
    );
  }
}
