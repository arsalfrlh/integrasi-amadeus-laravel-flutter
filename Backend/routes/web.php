<?php

use App\Http\Controllers\FlightController;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

Route::get('/flight',[FlightController::class,'index']);
Route::get('/flight/search',[FlightController::class,'searchFlight']);
Route::get('/flight/offer',[FlightController::class,'offerFlight']);
Route::post('/flight/booking',[FlightController::class,'bookingFlight']);

Route::get('/airport-search', [FlightController::class, 'searchAirport'])->name('airport.search'); //ajax
