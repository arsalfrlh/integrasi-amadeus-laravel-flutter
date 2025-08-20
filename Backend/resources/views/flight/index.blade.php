<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta http-equiv="X-UA-Compatible" content="ie=edge">
    <title>Document</title>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.0.0/dist/css/bootstrap.min.css" integrity="sha384-Gn5384xqQ1aoWXA+058RXPxPg6fy4IWvTNh0E263XmFcJlSAwiGgFAW/dAiS6JXm" crossorigin="anonymous">
</head>
<body>
    <div class="container">
        <h1>Cari Penerbangan</h1>
        <div class="card" style="width: 40rem;">
            @if ($errors->any())
                <div class="pt-3 alert-danger">
                    <ul>
                        @foreach ($errors->all() as $item)
                            <li>{{ $item }}</li>
                        @endforeach
                    </ul>
                </div>
            @endif
            <form action="/flight/search" method="GET">
                <div class="form-group">
                    <label for="formGroupExampleInput">Kota Asal (Origin)</label>
                    <select class="form-control airport" name="origin"></select>
                </div>
                <div class="form-group">
                    <label for="formGroupExampleInput">Kota Tujuan (Destination)</label>
                    <select class="form-control airport" name="destination"></select>
                </div>
                <div class="form-group">
                    <label for="formGroupExampleInput">Tanggal Berangkat (Depature)</label>
                    <input type="date" name="depature" class="form-control">
                </div>
                <div class="form-group">
                    <label for="formGroupExampleInput">Tanggal Kembali (Arrival)</label>
                    <input type="date" name="return_date" class="form-control">
                </div>
                <div class="form-group">
                    <label for="formGroupExampleInput">Dewasa</label>
                    <input type="number" name="adult" class="form-control">
                </div>
                <div class="form-group">
                    <label for="formGroupExampleInput">Anak anak</label>
                    <input type="number" name="child" class="form-control">
                </div>
                <div class="form-group">
                    <label for="formGroupExampleInput">Bayi</label>
                    <input type="number" name="infant" class="form-control">
                </div>
                <div class="form-group">
                    <label for="formGroupExampleInput">Kelass Penerbangan</label>
                    <select class="form-control" name="travel_class">
                        <option value=""></option>
                        <option value="ECONOMY">Ekonomi</option>
                        <option value="PREMIUM_ECONOMY">Premium Ekonomi</option>
                        <option value="BUSINESS">Bisnis</option>
                        <option value="FIRST">Pertama</option>
                    </select>
                </div>
                <div class="form-group">
                    <label for="formGroupExampleInput">Non Stop</label>
                    <select class="form-control" name="nonstop">
                        <option value="">---</option>
                        <option value="{{ true }}">iya</option>
                        <option value="{{ false }}">tidak</option>
                    </select>
                </div>
                <div class="form-group">
                    <label for="formGroupExampleInput">Mata Uang</label>
                    <input type="text" name="currency" class="form-control">
                </div>
                <div class="form-group">
                    <label for="formGroupExampleInput">Harga Max</label>
                    <input type="text" name="max_price" class="form-control">
                </div>
                <div class="form-group">
                    <input type="submit" value="Cari Penerbangan" class="btn btn-primary">
                </div>
            </form>
        </div>
    </div>

    <script>
    $(document).ready(function() {
        $('.airport').select2({
            placeholder: 'Cari bandara...',
            ajax: {
                url: '{{ route("airport.search") }}',
                dataType: 'json',
                delay: 250,
                data: function(params) {
                    return {
                        q: params.term // keyword yang diketik
                    };
                },
                processResults: function(data) {
                    return {
                        results: data
                    };
                },
                cache: true
            }
        });
    });
    </script>

    @if ($pesan = Session::get('gagal'))
        <script>
            Swal.fire({
            title: "{{ $pesan }}",
            icon: "error"
            });
        </script>        
    @endif
</body>
</html>