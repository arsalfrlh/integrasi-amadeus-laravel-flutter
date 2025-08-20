import 'package:amadeus/models/hotel.dart';
import 'package:amadeus/pages/boking_hotel_page.dart';
import 'package:amadeus/services/api_service.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';

class HotelPage extends StatefulWidget {
  HotelPage({required this.cityCode, required this.rating, required this.checkIn, required this.checkOut, this.currency});
  final String cityCode;
  String? rating, currency;
  String checkIn, checkOut;

  @override
  State<HotelPage> createState() => _HotelPageState();
}

class _HotelPageState extends State<HotelPage> {
  final ApiService apiService = ApiService();
  List<Hotel> hotelList = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchHotel();
  }

  Future<void> fetchHotel() async {
    setState(() {
      isLoading = true;
    });
    hotelList = await apiService.searchHotel(widget.cityCode, widget.rating ?? "");
    setState(() {
      isLoading = false;
    });
  }

  void _offer(BuildContext context, String hotelID, Hotel hotel)async{
    showDialog(
      context: context, 
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(),));

    final response = await apiService.offerHotel(hotelID, widget.checkIn, widget.checkOut, widget.currency);
    Navigator.of(context, rootNavigator: true).pop();

    if(response['success'] == true){
      final data = response['data'][0];
      final dataHotel = Hotel(
        hotelID: data['hotel']['hotelId'],
        nameHotel: data['hotel']['name'],
        cityName: hotel.cityName,
        address: hotel.address,
        postalCode: hotel.postalCode,
        total: data['offers'][0]['price']['total'],
        offerID: data['offers'][0]['id'],
        namaKasur: data['offers'][0]['room']['typeEstimated']['category'],
        detailKasur: data['offers'][0]['room']['description']['text'],
      );
      Navigator.push(context, MaterialPageRoute(builder: (context) => BokingHotelPage(hotel: dataHotel)));
    }else{
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        animType: AnimType.bottomSlide,
        title: "Error",
        desc: response['message'].toString(),
        btnOkOnPress: (){},
        btnOkColor: Colors.red,
      ).show();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xFFFF7643),
        title: const Text("Hotel"),
      ),
      body: isLoading
      ? Center(child: CircularProgressIndicator(),)
      : RefreshIndicator(
        onRefresh: fetchHotel,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: GridView.builder(
              itemCount: hotelList.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                childAspectRatio: 0.7,
                mainAxisSpacing: 20,
                crossAxisSpacing: 16,
              ),
              itemBuilder: (context, index) => ProductCard(
                hotel: hotelList[index],
                onPress: () => _offer(context, hotelList[index].hotelID, hotelList[index]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({
    Key? key,
    this.width = 140,
    this.aspectRetio = 1.02,
    required this.hotel,
    required this.onPress,
  }) : super(key: key);

  final double width, aspectRetio;
  final Hotel hotel;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: GestureDetector(
        onTap: onPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.02,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF979797).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Image.network("https://tse1.mm.bing.net/th/id/OIP.To6-fse_HU1mJ5W0qlZgVQHaE7?pid=Api&P=0&h=180", fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image, size: 120,),),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hotel.nameHotel,
              style: Theme.of(context).textTheme.bodyMedium,
              maxLines: 2,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    "${hotel.cityName} | ${hotel.postalCode}",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFFF7643),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis, // potong kalau kepanjangan
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

const String description =
    "Wireless Controller for PS4™ gives you what you want in your gaming from over precision control your games to sharing …";

const heartIcon =
    '''<svg width="18" height="16" viewBox="0 0 18 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path fill-rule="evenodd" clip-rule="evenodd" d="M16.5266 8.61383L9.27142 15.8877C9.12207 16.0374 8.87889 16.0374 8.72858 15.8877L1.47343 8.61383C0.523696 7.66069 0 6.39366 0 5.04505C0 3.69644 0.523696 2.42942 1.47343 1.47627C2.45572 0.492411 3.74438 0 5.03399 0C6.3236 0 7.61225 0.492411 8.59454 1.47627C8.81857 1.70088 9.18143 1.70088 9.40641 1.47627C11.3691 -0.491451 14.5629 -0.491451 16.5266 1.47627C17.4763 2.42846 18 3.69548 18 5.04505C18 6.39366 17.4763 7.66165 16.5266 8.61383Z" fill="#DBDEE4"/>
</svg>
''';
