<?php

namespace App\Http\Controllers;

use App\Models\Airport;
use Exception;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Validator;

// contoh request laravel list index 0, 1, 2
// "remarks" => [
//     "general" => [
//         [ // index 0
//             "subType" => "GENERAL_MISCELLANEOUS",
//             "text" => "ONLINE BOOKING FROM INCREIBLE VIAJES"
//         ],
//         [ // index 1
//             "subType" => "GENERAL_INFORMATION",
//             "text" => "THIS IS A TEST BOOKING"
//         ],
//         [ // index 2
//             "subType" => "GENERAL_CONTACT",
//             "text" => "CONTACT VIA EMAIL ONLY"
//         ]
//     ]
// ]

class FlightApiController extends Controller
{
    public function getAirport(){
        $data = Airport::all();
        return response()->json(['message' => "Menampilkan data Airport", 'success' => true, 'data' => $data]);
    }

    public function searchAirport(Request $request){
        $search = $request->get("search");
        if(strlen($search)){
            $data = Airport::where('iata_code','like',"%$search%")->orWhere('name','like',"%$search%")->orWhere('iso_country','like',"%$search%")->limit(20)->get();
        }else{
            $data = [];
        }
        return response()->json(['message' => "Menampilkan Hasil pencarian Airport", 'success' => true, 'data' => $data]);
    }

    public function searchFlight(Request $request){
        $validator = Validator::make($request->all(),[
            'origin' => 'required|max:3',
            'destination' => 'required|max:3',
            'depature' => 'required',
            'adult' => 'required|numeric'
        ]);

        if($validator->fails()){
            return response()->json(['message' => $validator->errors()->all(), 'success' => false]);
        }

        $apiKey = config('amadeus.apikey');
        $secretKey = config('amadeus.secretkey');

        if(empty($request->get("currency"))){
            $currency = "IDR";
        }else{
            $currency = $request->get('currency');
        }

        $query = array_filter([
            'originLocationCode' => $request->get("origin"),
            'destinationLocationCode' => $request->get("destination"),
            'departureDate' => $request->get("depature"),
            'returnDate' => $request->get("return_date"),
            'adults' => $request->get("adult"),
            'children' => $request->get("child"),
            'infants' => $request->get("infant"),
            'travelClass' => $request->get("travel_class"),
            'nonStop' => $request->get("nonstop"),
            'currencyCode' => $currency,
            'maxPrice' => $request->get("max_price"),
        ]);

        try{
            $respone = Http::asForm()->post('https://test.api.amadeus.com/v1/security/oauth2/token',[
                'grant_type' => 'client_credentials',
                'client_id' => $apiKey,
                'client_secret' => $secretKey,
            ]);

            $json = $respone->json();
            if($respone->failed()){
                return response()->json(['message' => $json['error_description'], 'success' => false]);
            }
            $aksesToken = $json['access_token'];
        }catch(Exception $e){
            return response()->json(['message' => $e->getMessage(), 'success' => false]);
        }

        try{
            $respone = Http::withToken($aksesToken)->get('https://test.api.amadeus.com/v2/shopping/flight-offers',$query);

            $json = $respone->json();
            if($respone->successful()){
                return response()->json(['message' => "Menampilkan hasil pencarian", 'success' => true, 'data' => $json['data']]);
            }else{
                return response()->json(['message' => $json['errors'], 'success' => false]);
            }
        }catch(Exception $e){
            return response()->json(['message' => $e->getMessage(), 'success' => false]);
        }
    }

    public function offerFlight(Request $request){
        $apiKey = config('amadeus.apikey');
        $secretKey = config('amadeus.secretkey');
        $flightOffer = $request->input();

        try{
            $respone = Http::asForm()->post('https://test.api.amadeus.com/v1/security/oauth2/token',[
                'grant_type' => 'client_credentials',
                'client_id' => $apiKey,
                'client_secret' => $secretKey,
            ]);

            $json = $respone->json();
            if($respone->failed()){
                return response()->json(['message' => $json['error_description'], 'success' => false]);
            }

            $aksesToken = $json['access_token'];
        }catch(Exception $e){
            return response()->json(['message' => $e->getMessage(), 'success' => false]);
        }

        try{
            $respone = Http::withToken($aksesToken)->post("https://test.api.amadeus.com/v1/shopping/flight-offers/pricing",[
                'data' => [
                    "type" => "flight-offers-pricing",
                    'flightOffers' => [
                        $flightOffer, //ini adalha contoh request dari index 0
                    ]
                ]
            ]);

            $json = $respone->json();
            if($respone->successful()){
                return response()->json(['message' => "Offer Price Penerbangan Berhasil", 'success' => true, 'data' => $json['data']]);
            }else{
                return $respone->json(['message' => $json['errors'], 'success' => false]);
            }
        }catch(Exception $e){
            return response()->json(['message' => $e->getMessage(), 'success' => false]);
        }
    }

    public function bookingFlight(Request $request){
        $validator = Validator::make($request->all(),[
            'flight_offer' => 'required|array',
            'traveller' => 'required|array',
        ]);

        if($validator->fails()){
            return response()->json(['message' => $validator->errors()->all(), 'success' => false]);
        }
        
        $generateTokenResponse = $this->generateToken(); //function generate Token dibawah
        $generateToken = $generateTokenResponse->getData(true);
        if($generateToken['success'] === true){
            $aksesToken = $generateToken['data'];
        }else{
            return response()->json(['message' => $generateToken['data'], 'success' => false]);
        }

        $flightOffer = $request->input("flight_offer");
        $traveler = $request->input("traveller");
        try{
            $respone = Http::withToken($aksesToken)->post("https://test.api.amadeus.com/v1/booking/flight-orders",[
                'data' => [
                    'type' => 'flight-offer',
                    'flightOffers' => [
                        $flightOffer
                    ],
                    'travelers' => [
                        $traveler,
                    ],
                    "remarks" => [
                        'general' => [
                            [ //request array key list index 0
                                "subType" => "GENERAL_MISCELLANEOUS",
                                "text" => "ONLINE BOOKING FROM INCREIBLE VIAJES",
                            ]
                        ],
                    ],
                    "ticketingAgreement" => [
                        "option" => "DELAY_TO_CANCEL",
                        "delay" => "6D",
                    ],
                ]
            ]);

            $json = $respone->json();
            if($respone->successful()){
                return response()->json(['message' => "Booking pesawat berhasil", 'success' => true, 'data' => $json['data']]);
            }else{
                return response()->json(['message' => $json['errors'], 'success' => false]);
            }
        }catch(Exception $e){
            return response()->json(['message' => $e->getMessage(), 'success' => false]);
        }
    }

    public function generateToken(){
        $apiKey = config('amadeus.apikey');
        $secretKey = config('amadeus.secretkey');

        try{
            $respone = Http::asForm()->post("https://test.api.amadeus.com/v1/security/oauth2/token",[
                'grant_type' => 'client_credentials',
                'client_id' => $apiKey,
                'client_secret' => $secretKey,
            ]);

            $json = $respone->json();
            if($respone->successful()){
                return response()->json(['success' => true, 'data' => $json['access_token']]);
            }else{
                return response()->json(['success' => false, 'data' => $json['error_description']]);
            }
        }catch(Exception $e){
            return response()->json(['success' => false, 'data' => $e->getMessage()]);
        }
    }
}
