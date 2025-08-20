<?php

namespace App\Http\Controllers;

use Exception;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Validator;

class HotelApiController extends Controller
{
    public function searchHotel(Request $request){
        $validator = Validator::make($request->all(),[
            'city_code' => 'required',
        ]);

        if($validator->fails()){
            return response()->json(['message' => $validator->errors()->all(), 'success' => false]);
        }

        $query = array_filter([
            'cityCode' => $request->get("city_code"),
            'ratings' => $request->get("rating"),
            'hotelSource' => "ALL",
        ]);

        $generateToken = $this->generateToken();
        if($generateToken['success'] == true){
            $aksesToken = $generateToken['data'];
        }else{
            return response()->json(['message' => $generateToken['data'], 'success' => false]);
        }

        try{
            $response = Http::withToken($aksesToken)->get("https://test.api.amadeus.com/v1/reference-data/locations/hotels/by-city",$query);
            
            $json = $response->json();
            if($response->successful()){
                return response()->json(['message' => "Menampilkan hasil pencarian hotel", 'success' => true, 'data' => $json['data']]);
            }else{
                return response()->json(['message' => $json['errors']]);
            }
        }catch(Exception $e){
            return response()->json(['message' => $e->getMessage(), 'success' => false]);
        }
    }

    public function offerHotel(Request $request){
        $validator = Validator::make($request->all(),[
            'hotel_id' => 'required',
            'checkin_date' => 'required',
            'checkout_date' => 'required',
        ]);

        if($validator->fails()){
            return response()->json(['message' => $validator->errors()->all(), 'success' => false]);
        }

        $generateToken = $this->generateToken();
        if($generateToken['success'] == true){
            $aksesToken = $generateToken['data'];
        }else{
            return response()->json(['message' => $generateToken['data'], 'success' => false]);
        }

        if(empty($request->get('currency'))){
            $currency = "IDR";
        }else{
            $currency = $request->get('currency');
        }

        $query = array_filter([
            'hotelIds' => $request->get('hotel_id'),
            'checkInDate' => $request->get('checkin_date'),
            'checkOutDate' => $request->get('checkout_date'),
            'currency' => $currency,
        ]);

        try{
            $response = Http::withToken($aksesToken)->get("https://test.api.amadeus.com/v3/shopping/hotel-offers",$query);

            $json = $response->json();
            if($response->successful()){
                return response()->json(['message' => "Offer hotel berhasil", 'success' => true, 'data' => $json['data']]);
            }else{
                return response()->json(['message' => $json['errors'], 'success' => false]);
            }
        }catch(Exception $e){
            return response()->json(['message' => $e->getMessage(), 'success' => false]);
        }
    }

    public function bookingHotel(Request $request){
        $validator = Validator::make($request->all(),[
            'title' => 'required',
            'nama_depan' => 'required',
            'nama_belakang' => 'required',
            'phone' => 'required',
            'email' => 'required',
            'offer_id' => 'required',
            'card_number' => 'required',
            'expire' => 'required',
        ]);

        if($validator->fails()){
            return response()->json(['message' => $validator->errors()->all(), 'success' => false]);
        }

        $generateToken = $this->generateToken();
        if($generateToken['success'] == true){
            $aksesToken = $generateToken['data'];
        }else{
            return response()->json(['message' => $generateToken['data'], 'success' => false]);
        }

        try{
            $response = Http::withToken($aksesToken)->withHeaders(['Content-Type' => 'application/json', 'Accept' => 'application/json'])->post("https://test.api.amadeus.com/v2/booking/hotel-orders",[
                'data' => [
                    "type" => 'hotel-order',
                    'guests' => [ //list
                        [ //index 0
                            "tid" => 1,
                            "title" => $request->title,
                            'firstName' => $request->nama_depan,
                            'lastName' => $request->nama_belakang,
                            'phone' => $request->phone,
                            "email" => $request->email,
                        ]
                    ],
                    "travelAgent" => [
                        "contact" => [
                            "email" => $request->email,
                        ],
                    ],
                    "roomAssociations" => [ //list
                        [ //index 0
                            "guestReferences" => [ //list
                                [ //index 0
                                    "guestReference" => "1"
                                ]
                            ],
                            "hotelOfferId" => $request->offer_id
                        ]
                    ],
                    "payment" => [
                        "method" => "CREDIT_CARD",
                        "paymentCard" => [
                            "paymentCardInfo" => [
                                "vendorCode" => "VI",
                                "cardNumber" => $request->card_number,
                                "expiryDate" => $request->expire,
                                "holderName" => $request->nama_depan . ' ' . $request->nama_belakang,
                            ]
                        ]
                    ]
                ]
            ]);
            
            $json = $response->json();
            if($response->successful()){
                return response()->json(['message' => "Booking hotel berhasil", 'success' => true, 'data' => $json['data']]);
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
            $response = Http::asForm()->post("https://test.api.amadeus.com/v1/security/oauth2/token",[
                'grant_type' => 'client_credentials',
                'client_id' => $apiKey,
                'client_secret' => $secretKey,
            ]);
            
            $json = $response->json();
            if($response->successful()){
                $data = [
                    'data' => $json['access_token'],
                    'success' => true,
                ];
                return $data;
            }else{
                $data = [
                    'data' => $json['error_description'],
                    'success' => false,
                ];
                return $data;
            }
        }catch(Exception $e){
            $data = [
                'data' => $e->getMessage(),
                "success" => false,
            ];
            return $data;
        }
    }
}
