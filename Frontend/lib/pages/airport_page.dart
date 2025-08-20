import 'package:amadeus/models/airport.dart';
import 'package:amadeus/services/api_service.dart';
import 'package:flutter/material.dart';

class AirportPage extends StatefulWidget {
  const AirportPage({super.key});

  @override
  State<AirportPage> createState() => _AirportPageState();
}

class _AirportPageState extends State<AirportPage> {
  final ApiService apiService = ApiService();
  List<Airport> airportList = [];
  bool isLoading = false;
  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchAirport();
  }

  //function utk set list dari apiservice
  Future<void> fetchAirport()async{
    setState(() {
      isLoading = true;
    });
    airportList = await apiService.searchAirport(searchController.text);
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: false,
        elevation: 0,
        backgroundColor: const Color(0xFF00BF6D),
        foregroundColor: Colors.white,
        title: const Text("Search Airport"),
      ),
      body: Column(
        children: [
          // Appbar search
          Container(
            margin: const EdgeInsets.only(bottom: 16.0),
            padding: const EdgeInsets.fromLTRB(
              16.0,
              0,
              16.0,
              16.0,
            ),
            color: const Color(0xFF00BF6D),
            child: Form(
              child: TextFormField(
                autofocus: true,
                textInputAction: TextInputAction.search,
                onFieldSubmitted: (value) {
                  setState(() { //akan mengsetstate isi dari textfield kedalam search
                    searchController.text = value;
                  });
                  fetchAirport(); //mentrigger fetchList setelah mengeksekusi set di atas
                },
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  prefixIcon: Icon(
                    Icons.search,
                    color: const Color(0xFF1D1D35).withOpacity(0.64),
                  ),
                  hintText: "Search Airport",
                  hintStyle: TextStyle(
                    color: const Color.fromARGB(255, 243, 243, 253).withOpacity(0.64),
                  ),
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16.0 * 1.5, vertical: 16.0),
                  border: const OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.all(Radius.circular(50)),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: SafeArea(
              child: searchController.text.isEmpty
              ? Center(child: Text("Cari Airport"),) //jika textfield kosong akan menampilkan teks
              : isLoading
                ? Center(child: CircularProgressIndicator(),)
                : RefreshIndicator(
                  onRefresh: fetchAirport,
                  child: ListView(
                          children: [
                            // For demo
                            ...List.generate(
                              airportList.length,
                              (index) => CallHistoryCard(
                                airport: airportList[index],
                              ),
                            ),
                          ],
                      ),
                ),
            ),
          ),
        ],
      ),
    );
  }
}

class CallHistoryCard extends StatelessWidget {
  CallHistoryCard({
    super.key,
    required this.airport,
  });

  Airport airport;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 16.0 / 2,
      ),
      title: Text(airport.city),
      subtitle: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0 / 2),
        child: Row(
          children: [
            Text(
              "IATA Code: ${airport.iataCode}, Country: ${airport.country}",
              style: TextStyle(
                color: Theme.of(context)
                    .textTheme
                    .bodyLarge!
                    .color!
                    .withOpacity(0.64),
              ),
            ),
          ],
        ),
      ),
    );
  }
}