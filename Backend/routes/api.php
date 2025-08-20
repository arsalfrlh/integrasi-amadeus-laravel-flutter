<?php

use App\Http\Controllers\FlightApiController;
use App\Http\Controllers\HotelApiController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');

Route::get('/airport',[FlightApiController::class,'getAirport']);
Route::get('/airport/search',[FlightApiController::class,'searchAirport']);

Route::get('/flight/search',[FlightApiController::class,'searchFlight']);
Route::post('/flight/offer',[FlightApiController::class,'offerFlight']);
Route::post('/flight/booking',[FlightApiController::class,'bookingFlight']);

Route::get('/hotel/search',[HotelApiController::class,'searchHotel']);
Route::get('/hotel/offer',[HotelApiController::class,'offerHotel']);
Route::post('/hotel/booking',[HotelApiController::class,'bookingHotel']);