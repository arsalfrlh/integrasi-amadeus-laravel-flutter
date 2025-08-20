import 'dart:convert';

import 'package:amadeus/models/airport.dart';
import 'package:amadeus/models/hotel.dart';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl = "http://10.0.2.2:8000/api";

      // contoh request list index 0, 1, 2
      //   body: json.encode({
      //   "general": [
      //     { //index 0
      //       "subType": "GENERAL_MISCELLANEOUS",
      //       "text": "ONLINE BOOKING FROM INCREIBLE VIAJES"
      //     },
      //     { //index 2
      //       "subType": "GENERAL_INFORMATION",
      //       "text": "THIS IS A TEST BOOKING"
      //     },
      //     { //index 3
      //       "subType": "GENERAL_CONTACT",
      //       "text": "CONTACT VIA EMAIL ONLY"
      //     }
      //   ]
      // }));

  Future<List<Airport>> getAllAirport() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/airport'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((item) => Airport.fromJson(item)).toList();
      } else {
        throw Exception(json.decode(response.body));
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<List<Airport>> searchAirport(String search)async{
    try{
      final response = await http.get(Uri.parse("$baseUrl/airport/search?search=$search"));
      if(response.statusCode == 200){
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((item) => Airport.fromJson(item)).toList();
      }else{
        throw Exception(json.decode(response.body));
      }
    }catch(e){
      throw Exception(e);
    }
  }

  Future<Map<String, dynamic>> searchFlight(String origin, String destination, String depature, String returnDate, int adult, dynamic child, dynamic infant, String? travelClass, dynamic nonStop, String? currency, dynamic maxPrice)async{
    try{
      final response = await http.get(
        Uri.parse('$baseUrl/flight/search?origin=$origin&destination=$destination&depature=$depature&return_date=$returnDate&adult=$adult&child=$child&infant=$infant&travel_class=$travelClass&nonstop=$nonStop&currency=$currency&max_price=$maxPrice'));
      if(response.statusCode == 200){
        return json.decode(response.body);
      }else{
        return{
          "success": false,
          "message": json.decode(response.body),
        };
      }
    }catch(e){
      return{
        "success": false,
        "message": e,
      };
    }
  }

  Future<Map<String, dynamic>> offerFlight(dynamic flight)async{
    try{
      final response = await http.post(Uri.parse("$baseUrl/flight/offer"),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(flight));

      if(response.statusCode == 200){
        return json.decode(response.body);
      }else{
        return{
          "success": false,
          "message": json.decode(response.body),
        };
      }
    }catch(e){
      return{
        "success": false,
        "message": e,
      };
    }
  }

  Future<Map<String, dynamic>> bookingFlight(
      dynamic flight,
      String tangalLahir,
      String namaDepan,
      String namaBelakang,
      String kelamin,
      String email,
      String phone,
      int callingCode,
      String tempatLahir,
      String tempatTerbit,
      String tanggalTerbit,
      String nomor,
      String expirePasport,
      String nationalCountry) async {
    try{
      final response = await http.post(Uri.parse("$baseUrl/flight/booking"),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        "flight_offer": flight,
        "traveller": {
          "id": 1,
          "dateOfBirth": tangalLahir,
          "name": {
            "firstName": namaDepan,
            "lastName": namaBelakang,
          },
          "gender": kelamin,
          "contact": {
            "emailAddress": email,
            "phones": [ //isinya request list
              { //index 0
                "deviceType": "MOBILE",
                "countryCallingCode": callingCode,
                "number": phone,
              }
            ]
          },
          "documents": [ //isinya request list
            { //index 0
              "documentType": "PASSPORT",
              "birthPlace": tempatLahir,
              "issuanceLocation": tempatTerbit,
              "issuanceDate": tanggalTerbit,
              "number": nomor,
              "expiryDate": expirePasport,
              "issuanceCountry": nationalCountry,
              "validityCountry": nationalCountry,
              "nationality": nationalCountry,
              "holder": true,
            }
          ]
        }
      }));

      if(response.statusCode == 200){
        return json.decode(response.body);
      }else{
        return{
          "success": false,
          "message": json.decode(response.body),
        };
      }
    }catch(e){
      return{
        "success": false,
        "message": e,
      };
    }
  }

  Future<List<Hotel>> searchHotel(String cityCode, String rating)async{
    try{
      final response = await http.get(Uri.parse("$baseUrl/hotel/search?city_code=$cityCode&rating=$rating"));
      if(response.statusCode == 200){
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((item) => Hotel.fromJson(item)).toList();
      }else{
        throw Exception(json.decode(response.body));
      }
    }catch(e){
      throw Exception(e);
    }
  }

  Future<Map<String, dynamic>> offerHotel(String hotelID, String checkIn, String checkOut, String? currency)async{
    try{
      final response = await http.get(Uri.parse('$baseUrl/hotel/offer?hotel_id=$hotelID&checkin_date=$checkIn&checkout_date=$checkOut&currency=$currency'));
      if(response.statusCode == 200){
        return json.decode(response.body);
      }else{
        return{
          "success": false,
          "message": json.decode(response.body),
        };
      }
    }catch(e){
      return{
        "success": false,
        "message": e,
      };
    }
  }

  Future<Map<String, dynamic>> bookingHotel(String title, String namaDepan, String namaBelakang, String formatPhone, String email, String offerID, String cardNumber, String expired)async{
    try{
      final response = await http.post(Uri.parse('$baseUrl/hotel/booking'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        "title": title,
        "nama_depan": namaDepan,
        "nama_belakang": namaBelakang,
        "phone": formatPhone,
        "email": email,
        "offer_id": offerID,
        "card_number": cardNumber,
        "expire": expired,
      }));

      if(response.statusCode == 200){
        return json.decode(response.body);
      }else{
        return{
          "success": false,
          "message": json.decode(response.body),
        };
      }
    }catch(e){
      return{
        'success': false,
        "message": e,
      };
    }
  }
}
