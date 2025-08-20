import 'package:amadeus/services/api_service.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

class BookingPage extends StatefulWidget {
  BookingPage({required this.flight, required this.segemet});
  dynamic flight;
  List<dynamic> segemet;

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final ApiService apiService = ApiService();
  String? tanggalLahir;
  final namaDepanController = TextEditingController();
  final namaBelakangController = TextEditingController();
  final kelaminController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final callingCodeController = TextEditingController();
  final tempatLahirController = TextEditingController();
  final tempatTerbitController = TextEditingController();
  String? tanggalTerbit;
  final nomorPassportController = TextEditingController();
  String? expiredPassport;
  final nationalCountryController = TextEditingController();

  void _booking(BuildContext context)async{
    if (tanggalLahir != null &&
        namaDepanController.text.isNotEmpty &&
        namaBelakangController.text.isNotEmpty &&
        kelaminController.text.isNotEmpty &&
        emailController.text.isNotEmpty &&
        phoneController.text.isNotEmpty &&
        callingCodeController.text.isNotEmpty &&
        tempatLahirController.text.isNotEmpty &&
        tempatTerbitController.text.isNotEmpty &&
        tanggalTerbit != null &&
        nomorPassportController.text.isNotEmpty &&
        expiredPassport != null &&
        nationalCountryController.text.isNotEmpty) {
      showDialog(
        context: context, 
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator(),));

      final response = await apiService.bookingFlight(
          widget.flight['flightOffers'][0],
          tanggalLahir!,
          namaDepanController.text,
          namaBelakangController.text,
          kelaminController.text,
          emailController.text,
          phoneController.text,
          int.parse(callingCodeController.text),
          tempatLahirController.text,
          tempatTerbitController.text,
          tanggalTerbit!,
          nomorPassportController.text,
          expiredPassport!,
          nationalCountryController.text);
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
            print(response['data']);
          },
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

  Future<void> pilihTanggalLahir(BuildContext context)async{
    final DateTime? pilih = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2101),
    );
    
    if(pilih != null){
      setState(() {
        tanggalLahir = DateFormat("yyyy-MM-dd").format(pilih);
      });
    }
  }

  Future<void> pilihTanggalTerbit(BuildContext context)async{
    final DateTime? pilih = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2101),
    );

    if(pilih != null){
      setState(() {
        tanggalTerbit = DateFormat("yyyy-MM-dd").format(pilih);
      });
    }
  }

  Future<void> pilihTanggalExpire(BuildContext context)async{
    final DateTime? pilih = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2101),
    );

    if(pilih != null){
      setState(() {
        expiredPassport = DateFormat("yyyy-MM-dd").format(pilih);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(100))),
              backgroundColor: Colors.black.withOpacity(0.5),
              padding: EdgeInsets.zero,
            ),
            child: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Info(
                name: widget.flight['type'],
                totalHarga: widget.flight['flightOffers'][0]['price']['total'],
                baseHarga: widget.flight['flightOffers'][0]['price']['base'],
                lastTicketing: DateTime.parse(widget.flight['flightOffers'][0]['lastTicketingDate']),
                iataCode: widget.flight['flightOffers'][0]['itineraries'][0]['segments'],
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const RequiredSectionTitle(title: "Daftar Perjalanan"),
                    const SizedBox(height: 16),
                    ...List.generate(
                      widget.segemet.length,
                      (index) => RoundedCheckboxListTile(
                        depature: widget.segemet[index]['departure']['iataCode'],
                        arrival: widget.segemet[index]['arrival']['iataCode'],
                        timeDepature: widget.segemet[index]['departure']['at'],
                        timeArrival: widget.segemet[index]['arrival']['at'],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SignUpForm(
                      tanggalLahir: tanggalLahir,
                      tanggalTerbit: tanggalTerbit,
                      tanggalExpire: expiredPassport,
                      pilihTanggalLahir: () => pilihTanggalLahir(context),
                      pilihTanggalTerbit: () => pilihTanggalTerbit(context),
                      pilihTanggalExpire: () => pilihTanggalExpire(context),
                      namaDepan: namaDepanController,
                      namaBelakang: namaBelakangController,
                      kelamin: kelaminController,
                      email: emailController,
                      phone: phoneController,
                      callingCode: callingCodeController,
                      tempatLahir: tempatLahirController,
                      tempatTerbit: tempatTerbitController,
                      nomorPassport: nomorPassportController,
                      nationalCountry: nationalCountryController,
                      booking: () => _booking(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16)
            ],
          ),
        ),
      ),
    );
  }
}

class Info extends StatelessWidget {
  Info({
    required this.name,
    required this.totalHarga,
    required this.baseHarga,
    required this.lastTicketing,
    required this.iataCode,
  });

  final String name;
  DateTime lastTicketing;
  List<dynamic> iataCode;
  dynamic totalHarga, baseHarga;

  @override
  Widget build(BuildContext context) {
  final double hargaDoubleTotal = double.tryParse(totalHarga) ?? 0;
  final String hargaTotalFormatted = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(hargaDoubleTotal);

  final double hargaDoubleBase = double.tryParse(baseHarga) ?? 0;
  final String hargaBaseFormatted = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(hargaDoubleBase);

  final String formattedDateTiket = DateFormat("dd-MM-yyyy").format(lastTicketing);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1.33,
          child: Image.network(
            "https://tse2.mm.bing.net/th/id/OIP.r7ftggCEaEsvtlwCdY-1FgHaFj?pid=Api&P=0&h=180",
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                "Detail Penerbangan Pesawat, last tiket: ${formattedDateTiket}, base Harga: ${hargaBaseFormatted}",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              PriceRangeAndFoodtype(
                totalPrice: hargaTotalFormatted,
                iataCode: iataCode,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PriceRangeAndFoodtype extends StatelessWidget {
  PriceRangeAndFoodtype({
    required this.totalPrice,
    required this.iataCode,
  });

  final String totalPrice;
  List<dynamic> iataCode;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text("Total: ${totalPrice}", style: Theme.of(context).textTheme.bodyMedium),
        ...List.generate(
          iataCode.length,
          (index) => Row(
            children: [
              buildSmallDot(),
              Text(iataCode[index]['departure']['iataCode'],
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
        SizedBox(width: 15,),
        ...List.generate(
          iataCode.length,
          (index) => Row(
            children: [
              buildSmallDot(),
              Text(iataCode[index]['arrival']['iataCode'],
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }

  Padding buildSmallDot() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: SmallDot(),
    );
  }
}

class SmallDot extends StatelessWidget {
  const SmallDot({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 4,
      width: 4,
      decoration: BoxDecoration(
        color: Theme.of(context).textTheme.bodyLarge!.color!.withOpacity(0.4),
        shape: BoxShape.circle,
      ),
    );
  }
}

class RoundedCheckboxListTile extends StatelessWidget {
  RoundedCheckboxListTile({
    required this.depature, required this.arrival, required this.timeDepature, required this.timeArrival,
  });
  final String depature, arrival, timeDepature, timeArrival;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          onTap: (){},
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Column(
              children: [
                Text(
                  "From: ${depature} Time: ${timeDepature}",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF010F07).withOpacity(0.84),
                      height: 1),
                ),
                SizedBox(height: 10,),
                Text(
                  "To: ${arrival} Time: ${timeArrival}",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF010F07).withOpacity(0.84),
                      height: 1),
                )
              ],
            ),
          ),
        ),
        const Divider(),
      ],
    );
  }
}

class RequiredSectionTitle extends StatelessWidget {
  const RequiredSectionTitle({
    super.key,
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          maxLines: 1,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          decoration: BoxDecoration(
              color: const Color(0xFFEF9920).withOpacity(0.2),
              borderRadius: const BorderRadius.all(Radius.circular(4))),
          child: Text(
            "Required".toUpperCase(),
            style: Theme.of(context)
                .textTheme
                .labelSmall!
                .copyWith(color: const Color(0xFFEF9920)),
          ),
        )
      ],
    );
  }
}


const authOutlineInputBorder = OutlineInputBorder(
  borderSide: BorderSide(color: Color(0xFF757575)),
  borderRadius: BorderRadius.all(Radius.circular(100)),
);

class SignUpForm extends StatefulWidget {
  const SignUpForm(
      {this.tanggalLahir,
      this.tanggalTerbit,
      this.tanggalExpire,
      required this.pilihTanggalLahir,
      required this.pilihTanggalTerbit,
      required this.pilihTanggalExpire,
      required this.namaDepan,
      required this.namaBelakang,
      required this.kelamin,
      required this.email,
      required this.phone,
      required this.callingCode,
      required this.tempatLahir,
      required this.tempatTerbit,
      required this.nomorPassport,
      required this.nationalCountry,
      required this.booking});
  final String? tanggalLahir, tanggalTerbit, tanggalExpire;
  final TextEditingController namaDepan,
      namaBelakang,
      kelamin,
      email,
      phone,
      callingCode,
      tempatLahir,
      tempatTerbit,
      nomorPassport,
      nationalCountry;
    final VoidCallback pilihTanggalLahir, pilihTanggalTerbit, pilihTanggalExpire, booking;

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final Map<String, dynamic> kelaminOptions = {
    "MALE": "Laki-laki",
    "FEMALE": "Perempuan",
  };

  @override
  Widget build(BuildContext context) {
    return Form(
      child: Column(
        children: [
          TextFormField(
            controller: TextEditingController(
              text: widget.tanggalLahir != null
                ? widget.tanggalLahir!
                : "Pilih Tanggal Lahir"
              ),
            textInputAction: TextInputAction.next,
            onTap: widget.pilihTanggalLahir,
            decoration: InputDecoration(
                hintText: "Enter your BirtDate",
                labelText: "BirtDate",
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintStyle: const TextStyle(color: Color(0xFF757575)),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                suffix: SvgPicture.string(
                  mailIcon,
                ),
                border: authOutlineInputBorder,
                enabledBorder: authOutlineInputBorder,
                focusedBorder: authOutlineInputBorder.copyWith(
                    borderSide: const BorderSide(color: Color(0xFFFF7643)))),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: TextFormField(
              controller: widget.namaDepan,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                  hintText: "Enter your Firts Name",
                  labelText: "Firts Name",
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  hintStyle: const TextStyle(color: Color(0xFF757575)),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  suffix: SvgPicture.string(
                    lockIcon,
                  ),
                  border: authOutlineInputBorder,
                  enabledBorder: authOutlineInputBorder,
                  focusedBorder: authOutlineInputBorder.copyWith(
                      borderSide: const BorderSide(color: Color(0xFFFF7643)))),
            ),
          ),
          TextFormField(
            controller: widget.namaBelakang,
            decoration: InputDecoration(
                hintText: "Enter your Last Name",
                labelText: "Last Name",
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintStyle: const TextStyle(color: Color(0xFF757575)),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                suffix: SvgPicture.string(
                  lockIcon,
                ),
                border: authOutlineInputBorder,
                enabledBorder: authOutlineInputBorder,
                focusedBorder: authOutlineInputBorder.copyWith(
                    borderSide: const BorderSide(color: Color(0xFFFF7643)))),
          ),
          SizedBox(height: 24,),
          DropdownButtonFormField<String>(
            value: widget.kelamin.text.isNotEmpty
            ? widget.kelamin.text
            : null,
            items: kelaminOptions.entries.map((entry){
                return DropdownMenuItem<String>(
                    value: entry.key,
                    child: Text(entry.value),
                );
            }).toList(),
            onChanged: (String? newValue){
                setState(() {
                  widget.kelamin.text = newValue!;
                });
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFF00BF6D).withOpacity(0.05),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16.0 * 1.5, vertical: 16.0),
              border: const OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.all(Radius.circular(50)),
              ),
            ),
            hint: const Text("Pilih Kelamin"),
          ),
          SizedBox(height: 24,),
          TextFormField(
            controller: widget.email,
            decoration: InputDecoration(
                hintText: "Enter your Email",
                labelText: "Email",
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintStyle: const TextStyle(color: Color(0xFF757575)),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                suffix: SvgPicture.string(
                  lockIcon,
                ),
                border: authOutlineInputBorder,
                enabledBorder: authOutlineInputBorder,
                focusedBorder: authOutlineInputBorder.copyWith(
                    borderSide: const BorderSide(color: Color(0xFFFF7643)))),
          ),
          SizedBox(height: 24,),
          TextFormField(
            controller: widget.phone,
            decoration: InputDecoration(
                hintText: "Enter your Phone",
                labelText: "Phone",
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintStyle: const TextStyle(color: Color(0xFF757575)),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                suffix: SvgPicture.string(
                  lockIcon,
                ),
                border: authOutlineInputBorder,
                enabledBorder: authOutlineInputBorder,
                focusedBorder: authOutlineInputBorder.copyWith(
                    borderSide: const BorderSide(color: Color(0xFFFF7643)))),
          ),
          SizedBox(height: 24,),
          TextFormField(
            controller: widget.callingCode,
            decoration: InputDecoration(
                hintText: "Enter your Calling Code (62)",
                labelText: "Calling Code",
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintStyle: const TextStyle(color: Color(0xFF757575)),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                suffix: SvgPicture.string(
                  lockIcon,
                ),
                border: authOutlineInputBorder,
                enabledBorder: authOutlineInputBorder,
                focusedBorder: authOutlineInputBorder.copyWith(
                    borderSide: const BorderSide(color: Color(0xFFFF7643)))),
          ),
          SizedBox(height: 24,),
          TextFormField(
            controller: widget.tempatLahir,
            decoration: InputDecoration(
                hintText: "Enter your Birdth Place",
                labelText: "Birdth Place",
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintStyle: const TextStyle(color: Color(0xFF757575)),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                suffix: SvgPicture.string(
                  lockIcon,
                ),
                border: authOutlineInputBorder,
                enabledBorder: authOutlineInputBorder,
                focusedBorder: authOutlineInputBorder.copyWith(
                    borderSide: const BorderSide(color: Color(0xFFFF7643)))),
          ),
          SizedBox(height: 24,),
          TextFormField(
            controller: widget.tempatTerbit,
            decoration: InputDecoration(
                hintText: "Enter your Issue Passport Place",
                labelText: "Issue Passport Place",
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintStyle: const TextStyle(color: Color(0xFF757575)),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                suffix: SvgPicture.string(
                  lockIcon,
                ),
                border: authOutlineInputBorder,
                enabledBorder: authOutlineInputBorder,
                focusedBorder: authOutlineInputBorder.copyWith(
                    borderSide: const BorderSide(color: Color(0xFFFF7643)))),
          ),
          SizedBox(height: 24,),
          TextFormField(
            controller: TextEditingController(
              text: widget.tanggalTerbit != null
                ? widget.tanggalTerbit!
                : "Pilih Tanggal Terbit Passport"
              ),
            onTap: widget.pilihTanggalTerbit,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
                hintText: "Enter your Issue Passport Date",
                labelText: "Issue Passport Date",
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintStyle: const TextStyle(color: Color(0xFF757575)),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                suffix: SvgPicture.string(
                  mailIcon,
                ),
                border: authOutlineInputBorder,
                enabledBorder: authOutlineInputBorder,
                focusedBorder: authOutlineInputBorder.copyWith(
                    borderSide: const BorderSide(color: Color(0xFFFF7643)))),
          ),
          SizedBox(height: 24,),
          TextFormField(
            controller: widget.nomorPassport,
            decoration: InputDecoration(
                hintText: "Enter your Nomor Passport",
                labelText: "Nomor Passport",
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintStyle: const TextStyle(color: Color(0xFF757575)),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                suffix: SvgPicture.string(
                  lockIcon,
                ),
                border: authOutlineInputBorder,
                enabledBorder: authOutlineInputBorder,
                focusedBorder: authOutlineInputBorder.copyWith(
                    borderSide: const BorderSide(color: Color(0xFFFF7643)))),
          ),
          SizedBox(height: 24,),
          TextFormField(
            controller: TextEditingController(
              text: widget.tanggalExpire != null
                ? widget.tanggalExpire!
                : "Pilih Tanggal Expired Passport"
              ),
            onTap: widget.pilihTanggalExpire,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
                hintText: "Enter your Expired Passport",
                labelText: "Expired Passport",
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintStyle: const TextStyle(color: Color(0xFF757575)),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                suffix: SvgPicture.string(
                  mailIcon,
                ),
                border: authOutlineInputBorder,
                enabledBorder: authOutlineInputBorder,
                focusedBorder: authOutlineInputBorder.copyWith(
                    borderSide: const BorderSide(color: Color(0xFFFF7643)))),
          ),
          SizedBox(height: 24,),
          TextFormField(
            controller: widget.nationalCountry,
            decoration: InputDecoration(
                hintText: "Enter your National Country (ID)",
                labelText: "National Country",
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintStyle: const TextStyle(color: Color(0xFF757575)),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                suffix: SvgPicture.string(
                  lockIcon,
                ),
                border: authOutlineInputBorder,
                enabledBorder: authOutlineInputBorder,
                focusedBorder: authOutlineInputBorder.copyWith(
                    borderSide: const BorderSide(color: Color(0xFFFF7643)))),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: widget.booking,
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: const Color(0xFFFF7643),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
            ),
            child: const Text("Booking"),
          )
        ],
      ),
    );
  }
}
// Icons
const mailIcon =
    '''<svg width="18" height="13" viewBox="0 0 18 13" fill="none" xmlns="http://www.w3.org/2000/svg">
<path fill-rule="evenodd" clip-rule="evenodd" d="M15.3576 3.39368C15.5215 3.62375 15.4697 3.94447 15.2404 4.10954L9.80876 8.03862C9.57272 8.21053 9.29421 8.29605 9.01656 8.29605C8.7406 8.29605 8.4638 8.21138 8.22775 8.04204L2.76041 4.11039C2.53201 3.94618 2.47851 3.62546 2.64154 3.39454C2.80542 3.16362 3.12383 3.10974 3.35223 3.27566L8.81872 7.20645C8.93674 7.29112 9.09552 7.29197 9.2144 7.20559L14.6469 3.27651C14.8753 3.10974 15.1937 3.16447 15.3576 3.39368ZM16.9819 10.7763C16.9819 11.4366 16.4479 11.9745 15.7932 11.9745H2.20765C1.55215 11.9745 1.01892 11.4366 1.01892 10.7763V2.22368C1.01892 1.56342 1.55215 1.02632 2.20765 1.02632H15.7932C16.4479 1.02632 16.9819 1.56342 16.9819 2.22368V10.7763ZM15.7932 0H2.20765C0.990047 0 0 0.998092 0 2.22368V10.7763C0 12.0028 0.990047 13 2.20765 13H15.7932C17.01 13 18 12.0028 18 10.7763V2.22368C18 0.998092 17.01 0 15.7932 0Z" fill="#757575"/>
</svg>''';

const lockIcon =
    '''<svg width="15" height="18" viewBox="0 0 15 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path fill-rule="evenodd" clip-rule="evenodd" d="M9.24419 11.5472C9.24419 12.4845 8.46279 13.2453 7.5 13.2453C6.53721 13.2453 5.75581 12.4845 5.75581 11.5472C5.75581 10.6098 6.53721 9.84906 7.5 9.84906C8.46279 9.84906 9.24419 10.6098 9.24419 11.5472ZM13.9535 14.0943C13.9535 15.6863 12.6235 16.9811 10.9884 16.9811H4.01163C2.37645 16.9811 1.04651 15.6863 1.04651 14.0943V9C1.04651 7.40802 2.37645 6.11321 4.01163 6.11321H10.9884C12.6235 6.11321 13.9535 7.40802 13.9535 9V14.0943ZM4.53488 3.90566C4.53488 2.31368 5.86483 1.01887 7.5 1.01887C8.28488 1.01887 9.03139 1.31943 9.59477 1.86028C10.1564 2.41387 10.4651 3.14066 10.4651 3.90566V5.09434H4.53488V3.90566ZM11.5116 5.12745V3.90566C11.5116 2.87151 11.0956 1.89085 10.3352 1.14028C9.5686 0.405 8.56221 0 7.5 0C5.2875 0 3.48837 1.7516 3.48837 3.90566V5.12745C1.52267 5.37792 0 7.01915 0 9V14.0943C0 16.2484 1.79913 18 4.01163 18H10.9884C13.2 18 15 16.2484 15 14.0943V9C15 7.01915 13.4773 5.37792 11.5116 5.12745Z" fill="#757575"/>
</svg>''';

const googleIcon =
    '''<svg width="16" height="17" viewBox="0 0 16 17" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15.9988 8.3441C15.9988 7.67295 15.9443 7.18319 15.8265 6.67529H8.1626V9.70453H12.6611C12.5705 10.4573 12.0807 11.5911 10.9923 12.3529L10.9771 12.4543L13.4002 14.3315L13.5681 14.3482C15.1099 12.9243 15.9988 10.8292 15.9988 8.3441Z" fill="#4285F4"/>
<path d="M8.16265 16.3254C10.3666 16.3254 12.2168 15.5998 13.5682 14.3482L10.9924 12.3528C10.3031 12.8335 9.37796 13.1691 8.16265 13.1691C6.00408 13.1691 4.17202 11.7452 3.51894 9.7771L3.42321 9.78523L0.903556 11.7352L0.870605 11.8268C2.2129 14.4933 4.9701 16.3254 8.16265 16.3254Z" fill="#34A853"/>
<path d="M3.519 9.77716C3.34668 9.26927 3.24695 8.72505 3.24695 8.16275C3.24695 7.6004 3.34668 7.05624 3.50994 6.54834L3.50537 6.44017L0.954141 4.45886L0.870669 4.49857C0.317442 5.60508 0 6.84765 0 8.16275C0 9.47785 0.317442 10.7204 0.870669 11.8269L3.519 9.77716Z" fill="#FBBC05"/>
<path d="M8.16265 3.15623C9.69541 3.15623 10.7293 3.81831 11.3189 4.3716L13.6226 2.12231C12.2077 0.807206 10.3666 0 8.16265 0C4.9701 0 2.2129 1.83206 0.870605 4.49853L3.50987 6.54831C4.17202 4.58019 6.00408 3.15623 8.16265 3.15623Z" fill="#EB4335"/>
</svg>''';

const facebookIcon =
    '''<svg width="8" height="15" viewBox="0 0 8 15" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M5.02224 14.8963V8.10133H7.30305L7.64452 5.45323H5.02224V3.7625C5.02224 2.99583 5.23517 2.4733 6.33467 2.4733L7.73695 2.47265V0.104232C7.49432 0.0720777 6.66197 0 5.6936 0C3.67183 0 2.28768 1.23402 2.28768 3.50037V5.4533H0.000976562V8.1014H2.28761V14.8963L5.02224 14.8963Z" fill="#3C5A9A"/>
</svg>''';

const twitterIcon =
    '''<svg width="16" height="14" viewBox="0 0 16 14" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15.9821 1.5867C15.3952 1.84714 14.7648 2.0232 14.102 2.10234C14.7785 1.69727 15.2967 1.05538 15.5414 0.291424C14.8988 0.673076 14.1955 0.941758 13.4622 1.0858C12.8654 0.449657 12.0143 0.0524902 11.0728 0.0524902C9.26556 0.0524902 7.79989 1.51757 7.79989 3.32586C7.79989 3.58208 7.82875 3.83204 7.88423 4.07203C5.16367 3.9353 2.75173 2.63213 1.13729 0.651959C0.855385 1.13557 0.694025 1.69786 0.694025 2.29779C0.694025 3.43331 1.27199 4.43519 2.15019 5.02206C1.63031 5.00595 1.12184 4.86563 0.66728 4.61281V4.65418C0.66728 6.24031 1.79545 7.56287 3.29302 7.86367C3.01792 7.93904 2.72921 7.97842 2.43053 7.97842C2.21936 7.97842 2.01448 7.95844 1.81433 7.92079C2.23089 9.22084 3.4398 10.1671 4.8718 10.1939C3.75149 11.0721 2.33986 11.5956 0.806669 11.5956C0.542595 11.5956 0.281606 11.5798 0.0253906 11.549C1.47425 12.478 3.19453 13.0203 5.04317 13.0203C11.0639 13.0203 14.3567 8.03242 14.3567 3.70685C14.3567 3.56484 14.3535 3.42389 14.3467 3.28344C14.9882 2.81942 15.542 2.24487 15.9821 1.5867Z" fill="#2DAAE1"/>
</svg>''';