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
        <h1>Data Booking</h1>
        <div class="card" style="width: 40rem;">
            <div class="card-body">
                <h5 class="card-title">{{ $flight['type'] }}</h5>
                <p class="card-text">Total: {{ number_format($flight['flightOffers'][0]['price']['total'],2,",",".") }} | Tiket Terakhir: {{ $flight['flightOffers'][0]['lastTicketingDate'] }}</p>
            </div>
            @foreach ($flight['flightOffers'][0]['itineraries'][0]['segments'] as $segment)
            <ul class="list-group list-group-flush">
                <li class="list-group-item mb-2">Dari: {{ $segment['departure']['iataCode'] }} | Pukul: {{ $segment['departure']['at'] }} | Terminal: {{ $segment['departure']['terminal'] ?? "-" }} | Durasi: {{ $segment['duration'] }}</li>
                <li class="list-group-item mb-2">Ke: {{ $segment['arrival']['iataCode'] }} | Pukul: {{ $segment['arrival']['at'] }} | Terminal: {{ $segment['arrival']['terminal'] ?? "-" }}</li>
            </ul>
            @endforeach
            <div class="card-body">
                <form action="/flight/booking" method="POST">
                    @csrf
                    <input type="hidden" value='@json($flight['flightOffers'])' name="flight">
                    <div class="row">
                        <div class="col">
                            <label for="formGroupExampleInput">Nama Depan</label>
                            <input type="text" class="form-control" id="formGroupExampleInput" placeholder="Nama Depan" name="nmdepan">
                        </div>
                        <div class="col">
                            <label for="formGroupExampleInput2">Nama Belakang</label>
                            <input type="text" class="form-control" id="formGroupExampleInput2" placeholder="Nama Belakang" name="nmbelakang">
                        </div>
                    </div>
                    <div class="row">
                        <div class="col">
                            <label for="formGroupExampleInput2">Tanggal Lahir</label>
                            <input type="date" class="form-control" id="formGroupExampleInput2" placeholder="Tanggal Lahir" name="tgl_lahir">
                        </div>
                        <div class="col">
                            <label for="formGroupExampleInput2">Jenis Kelamin</label>
                            <select name="gender" class="form-control">
                                <option value="MALE">Laki-laki</option>
                                <option value="FEMALE">Peremepuan</option>
                            </select>
                        </div>
                    </div>
                    <div class="form-group">
                        <label for="formGroupExampleInput2">Email</label>
                        <input type="email" class="form-control" id="formGroupExampleInput2" placeholder="Email" name="email">
                    </div>
                    <div class="row">
                        <div class="col">
                            <label for="formGroupExampleInput2">Calling Number</label>
                            <input type="number" class="form-control mb-3" id="formGroupExampleInput2" placeholder="Calling Phone (62)" name="calling_number">
                        </div>
                        <div class="col">
                            <label for="formGroupExampleInput2">Handphone</label>
                            <input type="number" class="form-control" id="formGroupExampleInput2" placeholder="No Handphone (08123456789)" name="phone">
                        </div>
                    </div>
                    <div class="row">
                        <div class="col">
                            <label for="formGroupExampleInput2">Tempat Lahir</label>
                            <input type="text" class="form-control mb-3" id="formGroupExampleInput2" placeholder="Tempat Lahir (Isekai)" name="tempat_lahir">
                        </div>
                        <div class="col">
                            <label for="formGroupExampleInput2">Tempat Terbit Passport</label>
                            <input type="text" class="form-control" id="formGroupExampleInput2" placeholder="Tempat Terbit Passport (Isekai)" name="issue_place">
                        </div>
                    </div>
                    <div class="row">
                        <div class="col">
                            <label for="formGroupExampleInput2">Tanggal Terbit Passport</label>
                            <input type="date" class="form-control" id="formGroupExampleInput2" placeholder="Tanggal Terbit" name="tgl_terbit">
                        </div>
                        <div class="col">
                            <label for="formGroupExampleInput2">Tanggal Expire Passport</label>
                            <input type="date" class="form-control" id="formGroupExampleInput2" placeholder="Tanggal Expire" name="tgl_expire">
                        </div>
                    </div>
                    <div class="row">
                        <div class="col">
                            <label for="formGroupExampleInput2">Nomor Passport</label>
                            <input type="number" class="form-control" id="formGroupExampleInput2" placeholder="Nomor Passport (00000000)" name="number_passport">
                        </div>
                        <div class="col">
                            <label for="formGroupExampleInput2">Country Terbit Passport</label>
                            <input type="text" class="form-control" id="formGroupExampleInput2" placeholder="Country Terbit (ID)" name="country">
                        </div>
                    </div>
                    <div class="card-body">
                        <input type="submit" value="Booking" class="btn btn-success">
                        <a href="/flight/search" class="btn btn-primary">Kembali</a>
                    </div>
                </form>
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