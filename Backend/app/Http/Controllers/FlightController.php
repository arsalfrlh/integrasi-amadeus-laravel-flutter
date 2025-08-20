<?php

namespace App\Http\Controllers;

use App\Models\Airport;
use Exception;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;

class FlightController extends Controller
{
    public function index(){
        $airport = Airport::all();
        return view('flight.index', ['tampil' => $airport]);
    }

    public function searchAirport(Request $request)
    {
        $search = $request->get('q'); // keyword dari AJAX
        $data = Airport::where('name', 'like', "%$search%")
            ->orWhere('municipality', 'like', "%$search%")
            ->orWhere('iata_code', 'like', "%$search%")
            ->limit(10)
            ->get();

        $formatted = [];

        foreach ($data as $airport) {
            $formatted[] = [
                'id' => $airport->iata_code,
                'text' => "{$airport->name} - {$airport->municipality} ({$airport->iata_code})"
            ];
        }

        return response()->json($formatted);
    }

    public function searchFlight(Request $request){
        $request->validate([
            'origin' => 'required|max:3',
            'destination' => 'required|max:3',
            'depature' => 'required',
            'adult' => 'required|numeric'
        ]);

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
            //asForm digunakan karena api "Content-Type: application/x-www-form-urlencoded" bukan json
            $respone = Http::asForm()->post('https://test.api.amadeus.com/v1/security/oauth2/token',[
                'grant_type' => 'client_credentials',
                'client_id' => $apiKey,
                'client_secret' => $secretKey,
            ]);

            $json = $respone->json();
            if($respone->failed()){
                return redirect()->back()->with('gagal', $json['error_description']);
            }
            $aksesToken = $json['access_token'];
        }catch(Exception $e){
            return redirect()->back()->with('gagal', $e->getMessage());
        }

        try{
            $respone = Http::withToken($aksesToken)->get('https://test.api.amadeus.com/v2/shopping/flight-offers',$query);

            $json = $respone->json();
            return view('flight.flight',['data' => $json])->with("success", "Berhasil menampilkan Pencarian Penerbangan");
        }catch(Exception $e){
            return redirect()->back()->with('gagal', $e->getMessage());
        }
    }

    public function offerFlight(Request $request){
        $offer = json_decode($request->offer, true);
        $apiKey = config('amadeus.apikey');
        $secretKey = config('amadeus.secretkey');

        try{
            $respone = Http::asForm()->post("https://test.api.amadeus.com/v1/security/oauth2/token",[
                'grant_type' => 'client_credentials',
                'client_id' => $apiKey,
                'client_secret' => $secretKey,
            ]);

            $json = $respone->json();
            if($respone->failed()){
                return redirect()->back()->with("gagal", $json['error_description']);
            }
            $aksesToken = $json['access_token'];
        }catch(Exception $e){
            return redirect()->back()->with("gagal", $e->getMessage());
        }

        try{
            $respone = Http::withToken($aksesToken)->post("https://test.api.amadeus.com/v1/shopping/flight-offers/pricing",[
                "data" => [
                    "type" => "flight-offers-pricing",
                    "flightOffers" => [
                            $offer
                    ]
                ]
            ]);

            $json = $respone->json();
            if($respone->successful()){
                return view('flight.booking', ['flight' => $json['data']]);
            }else{
                return redirect()->back()->with("gagal", $json['errors']);
            }
        }catch(Exception $e){
            dd($e->getMessage());
        }
    }

    public function bookingFlight(Request $request){
        $request->validate([
            'nmdepan' => 'required',
            'nmbelakang' => 'required',
            'tgl_lahir' => 'required',
            'gender' => 'required',
            'email' => 'required|email',
            'calling_number' => 'required',
            'phone' => 'required',
            'tempat_lahir' => 'required',
            'issue_place' => 'required',
            'tgl_terbit' => 'required',
            'tgl_expire' => 'required',
            'number_passport' => 'required',
            'country' => 'required'
        ]);

        $flight = json_decode($request->flight);
        $apiKey = config('amadeus.apikey');
        $secretKey = config('amadeus.secretkey');

        try{
            $respone = Http::asForm()->post("https://test.api.amadeus.com/v1/security/oauth2/token",[
                'grant_type' => 'client_credentials',
                'client_id' => $apiKey,
                'client_secret' => $secretKey,
            ]);

            $json = $respone->json();
            if($respone->failed()){
                return redirect()->back()->with("gagal", $json['error_description']);
            }
            $aksesToken = $json['access_token'];
        }catch(Exception $e){
            return redirect()->back()->with("gagal", $e->getMessage());
        }

        try{
            $respone = Http::withToken($aksesToken)->post("https://test.api.amadeus.com/v1/booking/flight-orders",[
                'data' => [
                    'type' => 'flight-offer',
                    'flightOffers' => $flight,
                    'travelers' => [
                        [
                            'id' => 1,
                            'dateOfBirth' => $request->tgl_lahir,
                            'name' => [
                                'firstName' => $request->nmdepan,
                                'lastName' => $request->nmbelakang,
                            ],
                            'gender' => $request->gender,
                            'contact' => [
                                'emailAddress' => $request->email,
                                'phones' => [
                                    [
                                        'deviceType' => "MOBILE",
                                        'countryCallingCode' => $request->calling_number,
                                        'number' => $request->phone
                                    ]
                                ]
                            ],
                            'documents' => [
                                [
                                    'documentType' => "PASSPORT",
                                    'birthPlace' => $request->tempat_lahir,
                                    'issuanceLocation' => $request->issue_place,
                                    'issuanceDate' => $request->tgl_terbit,
                                    'number' => $request->number_passport,
                                    'expiryDate' => $request->tgl_expire,
                                    'issuanceCountry' => $request->country,
                                    'validityCountry' => $request->country,
                                    'nationality' => $request->country,
                                    'holder' => true,
                                ]
                            ]
                        ]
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
            dd($json);
        }catch(Exception $e){
            dd($e->getMessage());
        }
    }
}
