import 'package:amadeus/pages/booking_page.dart';
import 'package:amadeus/services/api_service.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FlightPage extends StatefulWidget {
  FlightPage({required this.from, required this.to, required this.flight});
  final String from, to;
  List<dynamic> flight;

  @override
  State<FlightPage> createState() => _FlightPageState();
}

class _FlightPageState extends State<FlightPage> {
  final ApiService apiService = ApiService();

  void _offerFlight(BuildContext context, dynamic data)async{
    if(data != null){
      showDialog(
        context: context, 
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator(),));

      final response = await apiService.offerFlight(data);
      Navigator.of(context, rootNavigator: true).pop();

      if(response['success'] == true){
        AwesomeDialog(
          context: context,
          dialogType: DialogType.success,
          animType: AnimType.bottomSlide,
          dismissOnTouchOutside: false,
          title: "Sukses",
          desc: response['message'],
          btnOkOnPress: (){
            Navigator.push(context, MaterialPageRoute(builder: (context) => BookingPage(flight: response['data'], segemet: response['data']['flightOffers'][0]['itineraries'][0]['segments'])));
          }
        ).show();
      }else{
        AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          animType: AnimType.bottomSlide,
          dismissOnTouchOutside: false,
          title: "Error",
          desc: response['message'].toString(),
          btnOkOnPress: (){},
          btnOkColor: Colors.red,
        ).show();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xFFFF7643),
        title: const Text("Penerbangan Pesawat"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 16),
              ...List.generate(
                widget.flight.length,
                (index) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: OrderedItemCard(
                    offerFlight: () => _offerFlight(context, widget.flight[index]),
                    durasi: widget.flight[index]['itineraries'][0]['duration'],
                    name: widget.flight[index]['type'],
                    kursiTersedia: widget.flight[index]['numberOfBookableSeats'],
                    harga: widget.flight[index]['price']['grandTotal'],
                    oneWay: widget.flight[index]['oneWay'],
                  ),
                ),
              ),
              PriceRow(text: "Origin", from: widget.from),
              const SizedBox(height: 8),
              PriceRow(text: "Destination", from: widget.to),
            ],
          ),
        ),
      ),
    );
  }
}

class PriceRow extends StatelessWidget {
  const PriceRow({
    super.key,
    required this.text,
    required this.from,
  });

  final String text, from;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          text,
          style: const TextStyle(color: Color(0xFF010F07)),
        ),
        Text(
          from,
          style: const TextStyle(color: Color(0xFF010F07)),
        )
      ],
    );
  }
}

class OrderedItemCard extends StatelessWidget {
  OrderedItemCard({
    required this.durasi,
    required this.name,
    required this.kursiTersedia,
    required this.harga,
    required this.oneWay,
    required this.offerFlight,
  });
  String durasi, name;
  int kursiTersedia;
  bool oneWay;
  dynamic harga; //harganya dynamic karna ingin di konversi| contoh raw json "grandTotal": "4945400.00"
  final VoidCallback offerFlight;

  @override
  Widget build(BuildContext context) {
    //ingat stiap Widget Builder dan sebelum (@override || return) bisa membuat (stfl|stl)variabel atau (stl)logika if/else
    final double hargaDouble = double.tryParse(harga) ?? 0;
    final String hargaFormatted = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(hargaDouble);
            
    return GestureDetector(
      onTap: offerFlight,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Perjalanan: ${durasi} | Sisa Kursi: ${kursiTersedia} | ${oneWay ? "NonStop" : "Transit"}",
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    )
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                hargaFormatted,
                style: Theme.of(context)
                    .textTheme
                    .labelSmall!
                    .copyWith(color: const Color(0xFF22A45D)),
              )
            ],
          ),
          const SizedBox(height: 8),
          const Divider(),
        ],
      ),
    );
  }
}