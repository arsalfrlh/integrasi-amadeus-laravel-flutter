<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta http-equiv="X-UA-Compatible" content="ie=edge">
    <title>Document</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.0.0/dist/css/bootstrap.min.css" integrity="sha384-Gn5384xqQ1aoWXA+058RXPxPg6fy4IWvTNh0E263XmFcJlSAwiGgFAW/dAiS6JXm" crossorigin="anonymous">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
</head>
<body>
    <div class="container">

        <div class="row">
            <div class="col-md-12">
            <div class="container">

                <h1>Dafatar Jadwal Penerbangan</h1>

                <div class="row  row-cols-1 row-cols-md-5 g-4">
                    @foreach ($data['data'] as $flight)
                    <div data-aos="fade-up" data-aos-anchor-placement="top-center">
                    <div class="card mb-5 m-2" style="width: 18rem;">
                        <div class="card-body">
                            <h5 class="card-title">{{ $flight['type'] }}</h5>
                            <p class="card-text">Sisa Kursi: {{ $flight['numberOfBookableSeats'] }} | {{ $flight['oneWay'] ? "Non Stop" : "Transit" }} | Durasi: {{ $flight['itineraries'][0]['duration'] }} | Total: Rp {{ number_format($flight['price']['total'],2,",",".") }}</p>
                        </div>
                        <ul class="list-group list-group-flush">
                            @foreach ($flight['itineraries'][0]['segments'] as $segment) <!-- perulangannya (foreach) menggunakan perulangan sebelumnya ($flight)| bukan seperti ini $data['data'][itineraries][0]['segments'] jika seperti ini arraynya bingung karena isi $data['data'] itu list jdi bukan hanya 1 data array tapi banyak dan kita memanggilnya tanpa memilih index -->
                            <li class="list-group-item">From: {{ $segment['departure']['iataCode'] }}, Pukul: {{ $segment['departure']['at'] }}, Terminal: {{ $segment['departure']['terminal'] ?? "-" }}</li> <!-- gunakan tanda ?? karena tidak semua punya array terminal -->
                            <li class="list-group-item">To: {{ $segment['arrival']['iataCode'] }}, Pukul: {{ $segment['arrival']['at'] }}, Terminal: {{ $segment['arrival']['terminal'] ?? "-" }}</li>
                            @endforeach
                        </ul>
                        <div class="card-body">
                            <form action="/flight/offer" class="d-inline" method="GET">
                                <input type="hidden" name="offer" value='@json($flight)'>  <!-- data yang dikirim form harus di json_encode dulu karena isi datanya array -->
                                <input type="submit" value="Pesan" class="btn btn-success">
                            </form>
                        </div>
                    </div>
                    </div>
                    @endforeach

                </div>

            </div>
            </div>
        </div>

    </div>

    @if ($pesan = Session::get("success"))
        <script>
            Swal.fire({
            position: "center",
            icon: "success",
            title: "{{ $pesan }}",
            showConfirmButton: true,
            });
        </script>
    @endif

    @if ($pesan = Session::get("gagal"))
        <script>
            Swal.fire({
            position: "center",
            icon: "error",
            title: "{{ $pesan }}",
            showConfirmButton: true,
            });
        </script>
    @endif
</body>
</html>