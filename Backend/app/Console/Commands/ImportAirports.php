<?php

namespace App\Console\Commands;

use App\Models\Airport;
use Illuminate\Console\Command;
use League\Csv\Reader;
use League\Csv\Statement;
use Storage;
//install librarynya "composer require league/csv"
//setelah semuanya selesai import datanya ke database "php artisan import.airports"

class ImportAirports extends Command
{
    /**
     * The name and signature of the console command.
     *
     * @var string
     */
    protected $signature = 'import.airports';

    /**
     * The console command description.
     *
     * @var string
     */
    protected $description = 'Import airports.csv into database';

    /**
     * Execute the console command.
     */
    public function handle()
    {
        $file = storage_path('app/airports.csv');
        $csv = Reader::createFromPath($file, 'r');
        $csv->setHeaderOffset(0);

        $stm = (new Statement());
        $records = $stm->process($csv);

        $bar = $this->output->createProgressBar(count(iterator_to_array($records)));
        $bar->start();

        foreach($records as $record){
            if(!empty($record['iata_code'])){
                Airport::updateOrCreate(
                    ['iata_code' => $record['iata_code']],
                    [
                        'name' => $record['municipality'],
                        'iso_country' => $record['iso_country'],
                        'type' => $record['type']
                    ]
                    );
            }

            $bar->start();
        }

        $bar->finish();
        $this->info("\nImport Selesai");
    }
}
