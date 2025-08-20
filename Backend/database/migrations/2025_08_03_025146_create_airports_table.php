<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

//buat migration seperti ini "php artisan make:migration create_airports_table" dan "php artisan migrate"
//letakan file airports.csv di "storage/app/airports.csv" hasil download dari "https://ourairports.com/data/"
//buat file utk mengimport airports.csv "php artisan make:command ImportAirports" file akan dibuat di folde "app/Console/Commands/ImportAirports.php"

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('airports', function (Blueprint $table) {
            $table->id();
            $table->string('iata_code')->nullable()->index();
            $table->string('name');
            $table->string('municipality')->nullable();
            $table->string('iso_country')->nullable();
            $table->string('type')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('airports');
    }
};
