class Airport {
  final int id;
  final String iataCode;
  final String country;
  final String city;

  Airport({required this.id, required this.iataCode, required this.country, required this.city});
  factory Airport.fromJson(Map<String, dynamic> json){
    return Airport(
      id: json['id'],
      iataCode: json['iata_code'],
      country: json['iso_country'],
      city: json['name'],
    );
  }
}
