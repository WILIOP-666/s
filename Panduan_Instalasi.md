# Panduan Pemasangan "Tebak Yuk" di Roblox Studio

Dokumen ini berisi panduan lengkap struktur folder dan kode terbaru untuk menginstal minigame "Tebak Yuk" langsung secara manual (copy-paste) ke dalam Roblox Studio Anda.

> **Catatan:** Pastikan Anda sudah memiliki model fisik (`YesNoStation`) di dalam Folder `Workspace/AllStations` dan desain GUI (`ScreenGui` -> `UIManager`) di `StarterGui` sesuai rancangan di `Explorer.md` Anda.

---

## 1. ReplicatedStorage

Buatlah sebuah **Folder** di dalam `ReplicatedStorage` dan beri nama **`TebakYukSystem`**. Di dalam folder ini, buat 3 buah ModuleScript:

### A. Config_Module (ModuleScript)
Buat `ModuleScript` bernama `Config_Module` di dalam folder `TebakYukSystem` dan *paste* kode berikut:

```lua
local Config = {}

Config.RoundDuration = 180 -- detik (3 menit)
Config.WaitTimeBeforeStart = 3 -- detik
Config.ResultDisplayDuration = 5 -- detik
Config.MinTimeBetweenActions = 1 -- rate limit per detik

Config.MaxQuestionLength = 200 -- batas panjang karakter
Config.SoundVolume = 0.5 -- volume suara default
Config.ParticleDuration = 3 -- durasi particle win

Config.DefaultWord = "ERROR"

Config.UIText = {
	WaitingForPlayers = "Menunggu Pemain",
	StartingIn = "Memulai dalam %d...",
	TimeRemaining = "Waktu: %s",
	PlayerLeft = "Pemain keluar",
	WinMessage = "Penebak Menang!\nKata: %s",
	LoseMessage = "Waktu Habis!\nKata: %s",
	WrongGuess = "Salah, coba lagi",
	Category = "Kategori: %s",
	LetterCount = "Jumlah Huruf: %d",
}

Config.Word_Database = {
	Tokoh = {
		{ Word = "Jokowi", Clues = { [120] = "Seorang tokoh", [60] = "Pernah menjadi Presiden", [30] = "Sering blusukan" } },
		{ Word = "Soekarno", Clues = { [120] = "Seorang pahlawan", [60] = "Bapak Proklamator", [30] = "Presiden pertama Indonesia" } },
		{ Word = "Habibie", Clues = { [120] = "Seorang tokoh pintar", [60] = "Bisa membuat pesawat", [30] = "Presiden ketiga Indonesia" } },
		{ Word = "Raffi Ahmad", Clues = { [120] = "Seorang artis", [60] = "Suami Nagita Slavina", [30] = "Sultan Andara" } },
		{ Word = "Atta Halilintar", Clues = { [120] = "Seorang Youtuber", [60] = "Punya slogan Ashiap", [30] = "Suami Aurel" } },
		{ Word = "Deddy Corbuzier", Clues = { [120] = "Mantan pesulap", [60] = "Punya podcast besar", [30] = "Close the door" } },
		{ Word = "Raditya Dika", Clues = { [120] = "Penulis buku", [60] = "Stand-up comedian", [30] = "Marmut Merah Jambu" } },
		{ Word = "Baim Wong", Clues = { [120] = "Seorang artis", [60] = "Suka berbagi rezeki", [30] = "Bosque" } },
		{ Word = "Prabowo", Clues = { [120] = "Tokoh politik", [60] = "Menteri Pertahanan", [30] = "Ketua Partai Gerindra" } },
		{ Word = "Sule", Clues = { [120] = "Seorang pelawak", [60] = "Mantan host Ini Talkshow", [30] = "Ayah Rizky Febian" } },
		{ Word = "Agnez Mo", Clues = { [120] = "Penyanyi wanita", [60] = "Go Internasional", [30] = "Mantan artis cilik" } },
		{ Word = "Ahmad Dhani", Clues = { [120] = "Musisi", [60] = "Pentolan Dewa 19", [30] = "Suami Mulan Jameela" } },
		{ Word = "Raisa", Clues = { [120] = "Penyanyi wanita", [60] = "Istri Hamish Daud", [30] = "Pelantun Mantan Terindah" } },
		{ Word = "Isyana", Clues = { [120] = "Penyanyi wanita", [60] = "Bisa bernyanyi seriosa", [30] = "Lulusan sekolah musik" } },
		{ Word = "Najwa Shihab", Clues = { [120] = "Seorang jurnalis", [60] = "Punya acara talkshow", [30] = "Mata Najwa" } },
		{ Word = "Anies Baswedan", Clues = { [120] = "Tokoh politik", [60] = "Mantan Gubernur Jakarta", [30] = "Pernah jadi Mendikbud" } },
		{ Word = "Ganjar Pranowo", Clues = { [120] = "Tokoh politik", [60] = "Mantan Gubernur Jateng", [30] = "Rambut putih" } },
		{ Word = "Ariel Noah", Clues = { [120] = "Vokalis band", [60] = "Karisma kuat", [30] = "Mantan Peterpan" } },
		{ Word = "Iwan Fals", Clues = { [120] = "Musisi legendaris", [60] = "Lagu bertema kritik sosial", [30] = "Bento" } },
		{ Word = "Hotman Paris", Clues = { [120] = "Seorang pengacara", [60] = "Suka pakai cincin besar", [30] = "Kopi Johny" } },
		{ Word = "Reza Rahadian", Clues = { [120] = "Aktor terkenal", [60] = "Banyak bintangi film", [30] = "Pernah perankan Habibie" } },
		{ Word = "Iqbaal Ramadhan", Clues = { [120] = "Aktor dan musisi", [60] = "Mantan Coboy Junior", [30] = "Pemeran Dilan" } },
		{ Word = "Ivan Gunawan", Clues = { [120] = "Desainer", [60] = "Presenter TV", [30] = "Super Mega Bintang" } },
		{ Word = "Ruben Onsu", Clues = { [120] = "Presenter TV", [60] = "Pengusaha kuliner ayam", [30] = "Geprek Bensu" } },
		{ Word = "Andre Taulany", Clues = { [120] = "Pelawak", [60] = "Mantan vokalis Stinky", [30] = "Ketua geng motor" } },
		{ Word = "Judika", Clues = { [120] = "Penyanyi pria", [60] = "Suara tinggi", [30] = "Jebolan Indonesian Idol" } },
		{ Word = "Vincent", Clues = { [120] = "Presenter dan musisi", [60] = "Mantan Clubeighties", [30] = "Duo bersama Desta" } },
		{ Word = "Desta", Clues = { [120] = "Presenter dan drummer", [60] = "Mantan Clubeighties", [30] = "Botuna" } },
		{ Word = "Jerome Polin", Clues = { [120] = "Youtuber edukasi", [60] = "Kuliah di Jepang", [30] = "Mantappu Jiwa" } },
		{ Word = "Fadil Jaidi", Clues = { [120] = "Youtuber", [60] = "Suka isengi ayahnya", [30] = "Pak Muh" } },
		{ Word = "Cinta Laura", Clues = { [120] = "Aktris dan penyanyi", [60] = "Aksen campuran", [30] = "Becek ga ada ojek" } },
		{ Word = "Anya Geraldine", Clues = { [120] = "Selebgram", [60] = "Aktris serial web", [30] = "Layangan Putus" } },
		{ Word = "Reza Arap", Clues = { [120] = "Gamer", [60] = "Personil Weird Genius", [30] = "Lathi" } },
		{ Word = "Windah Basudara", Clues = { [120] = "Youtuber gaming", [60] = "Suka main game aneh", [30] = "Bocil Kematian" } },
		{ Word = "Jess No Limit", Clues = { [120] = "Youtuber gaming", [60] = "Pemain Mobile Legends", [30] = "Suami Sisca Kohl" } },
		{ Word = "Sisca Kohl", Clues = { [120] = "Tiktokers", [60] = "Suka mereview barang mahal", [30] = "Mari kita coba" } },
		{ Word = "Azka Corbuzier", Clues = { [120] = "Anak artis", [60] = "Jago bela diri", [30] = "Anak Deddy Corbuzier" } },
		{ Word = "Maudy Ayunda", Clues = { [120] = "Aktris dan penyanyi", [60] = "Sangat pintar", [30] = "Lulusan Stanford" } },
		{ Word = "Vidi Aldiano", Clues = { [120] = "Penyanyi pria", [60] = "Social butterfly", [30] = "Nuansa Bening" } },
		{ Word = "Tulus", Clues = { [120] = "Penyanyi pria", [60] = "Lagu puitis", [30] = "Hati-hati di jalan" } }
	},
	Hewan = {
		{ Word = "Gajah", Clues = { [120] = "Hewan darat terbesar", [60] = "Punya gading", [30] = "Belalainya panjang" } },
		{ Word = "Harimau", Clues = { [120] = "Hewan buas", [60] = "Kucing besar", [30] = "Kulitnya belang" } },
		{ Word = "Kucing", Clues = { [120] = "Hewan peliharaan", [60] = "Suka tidur", [30] = "Suaranya meong" } },
		{ Word = "Anjing", Clues = { [120] = "Hewan peliharaan setia", [60] = "Bisa menjaga rumah", [30] = "Suaranya guk guk" } },
		{ Word = "Kuda", Clues = { [120] = "Hewan herbivora", [60] = "Bisa ditunggangi", [30] = "Sering menarik andong" } },
		{ Word = "Sapi", Clues = { [120] = "Hewan ternak besar", [60] = "Menghasilkan susu", [30] = "Dagingnya sering dimakan" } },
		{ Word = "Kambing", Clues = { [120] = "Hewan ternak", [60] = "Punya janggut", [30] = "Suaranya mbek" } },
		{ Word = "Singa", Clues = { [120] = "Hewan buas", [60] = "Si jantan punya surai", [30] = "Raja Hutan" } },
		{ Word = "Jerapah", Clues = { [120] = "Hewan herbivora", [60] = "Tinggi sekali", [30] = "Lehernya panjang" } },
		{ Word = "Zebra", Clues = { [120] = "Hewan mirip kuda", [60] = "Dari Afrika", [30] = "Kulitnya belang hitam putih" } },
		{ Word = "Buaya", Clues = { [120] = "Reptil besar", [60] = "Hidup di dua alam", [30] = "Kulitnya bersisik keras" } },
		{ Word = "Ular", Clues = { [120] = "Reptil tanpa kaki", [60] = "Beberapa berbisa", [30] = "Suka mendesis" } },
		{ Word = "Katak", Clues = { [120] = "Hewan amfibi", [60] = "Suka melompat", [30] = "Tadinya berupa kecebong" } },
		{ Word = "Burung Hantu", Clues = { [120] = "Hewan nokturnal", [60] = "Leher bisa berputar jauh", [30] = "Suaranya seram" } },
		{ Word = "Elang", Clues = { [120] = "Burung pemangsa", [60] = "Penglihatan sangat tajam", [30] = "Suka terbang tinggi" } },
		{ Word = "Kelelawar", Clues = { [120] = "Mamalia bisa terbang", [60] = "Tidur terbalik", [30] = "Sering muncul di gua" } },
		{ Word = "Lumba-lumba", Clues = { [120] = "Mamalia air", [60] = "Sangat cerdas", [30] = "Suka melompat di laut" } },
		{ Word = "Paus", Clues = { [120] = "Mamalia air terbesar", [60] = "Bernapas dengan paru-paru", [30] = "Menyemburkan air dari punggung" } },
		{ Word = "Hiu", Clues = { [120] = "Ikan karnivora", [60] = "Sangat ditakuti di laut", [30] = "Punya sirip tajam di punggung" } },
		{ Word = "Pinguin", Clues = { [120] = "Burung yang tidak bisa terbang", [60] = "Jago berenang", [30] = "Hidup di kutub es" } },
		{ Word = "Beruang", Clues = { [120] = "Mamalia besar", [60] = "Suka makan madu", [30] = "Tidur panjang saat musim dingin" } },
		{ Word = "Panda", Clues = { [120] = "Hewan dari China", [60] = "Suka makan bambu", [30] = "Warnanya hitam putih" } },
		{ Word = "Kanguru", Clues = { [120] = "Hewan dari Australia", [60] = "Bergerak dengan melompat", [30] = "Punya kantung di perut" } },
		{ Word = "Koala", Clues = { [120] = "Hewan dari Australia", [60] = "Suka makan daun ekaliptus", [30] = "Suka menempel di pohon" } },
		{ Word = "Tikus", Clues = { [120] = "Hewan pengerat", [60] = "Sering jadi hama", [30] = "Takut pada kucing" } },
		{ Word = "Kelinci", Clues = { [120] = "Hewan lucu", [60] = "Telinganya panjang", [30] = "Suka makan wortel" } },
		{ Word = "Nyamuk", Clues = { [120] = "Serangga kecil", [60] = "Bisa menularkan penyakit", [30] = "Suka menghisap darah" } },
		{ Word = "Lalat", Clues = { [120] = "Serangga", [60] = "Sering di tempat kotor", [30] = "Suka hinggap di makanan" } },
		{ Word = "Semut", Clues = { [120] = "Serangga kecil", [60] = "Hidup berkoloni", [30] = "Suka yang manis-manis" } },
		{ Word = "Kupu-kupu", Clues = { [120] = "Serangga cantik", [60] = "Sayapnya berwarna-warni", [30] = "Berasal dari ulat" } },
		{ Word = "Lebah", Clues = { [120] = "Serangga", [60] = "Bisa menyengat", [30] = "Menghasilkan madu" } },
		{ Word = "Laba-laba", Clues = { [120] = "Punya delapan kaki", [60] = "Beberapa beracun", [30] = "Membuat jaring" } },
		{ Word = "Cicak", Clues = { [120] = "Reptil kecil", [60] = "Bisa merayap di dinding", [30] = "Suka memutuskan ekor" } },
		{ Word = "Komodo", Clues = { [120] = "Kadal terbesar", [60] = "Hewan purba", [30] = "Ada di Nusa Tenggara" } },
		{ Word = "Badak", Clues = { [120] = "Hewan berukuran besar", [60] = "Kulitnya tebal", [30] = "Punya cula di hidung" } },
		{ Word = "Monyet", Clues = { [120] = "Hewan primata", [60] = "Pintar memanjat", [30] = "Suka makan pisang" } },
		{ Word = "Gorila", Clues = { [120] = "Primata besar", [60] = "Sangat kuat", [30] = "Suka menepuk dada" } },
		{ Word = "Orangutan", Clues = { [120] = "Primata berbulu merah", [60] = "Asli dari Indonesia", [30] = "Banyak di Kalimantan" } },
		{ Word = "Unta", Clues = { [120] = "Hewan gurun", [60] = "Tahan tidak minum lama", [30] = "Punya punuk" } },
		{ Word = "Bebek", Clues = { [120] = "Unggas air", [60] = "Suaranya kwek kwek", [30] = "Telurnya sering diasinkan" } }
	},
	Makanan = {
		{ Word = "Nasi Goreng", Clues = { [120] = "Makanan berat", [60] = "Berbahan dasar beras yang dimasak", [30] = "Sering dijual gerobakan malam hari" } },
		{ Word = "Sate", Clues = { [120] = "Makanan dari daging", [60] = "Dipotong kecil dan ditusuk", [30] = "Biasanya pakai bumbu kacang" } },
		{ Word = "Bakso", Clues = { [120] = "Makanan berkuah", [60] = "Terbuat dari daging giling", [30] = "Bentuknya bulat" } },
		{ Word = "Mie Ayam", Clues = { [120] = "Makanan berkuah", [60] = "Menggunakan mie kuning", [30] = "Ditaburi potongan daging ayam" } },
		{ Word = "Rendang", Clues = { [120] = "Makanan daging", [60] = "Masaknya butuh waktu lama", [30] = "Makanan khas Padang terenak di dunia" } },
		{ Word = "Gado-gado", Clues = { [120] = "Makanan dari sayuran", [60] = "Mirip salad", [30] = "Disiram bumbu kacang" } },
		{ Word = "Soto", Clues = { [120] = "Makanan berkuah kuning", [60] = "Ada daging ayam atau sapi", [30] = "Sering dimakan dengan nasi" } },
		{ Word = "Rawon", Clues = { [120] = "Makanan khas Jawa Timur", [60] = "Kuahnya berwarna hitam", [30] = "Menggunakan kluwek" } },
		{ Word = "Gudeg", Clues = { [120] = "Makanan khas Yogyakarta", [60] = "Rasanya manis", [30] = "Terbuat dari nangka muda" } },
		{ Word = "Pempek", Clues = { [120] = "Makanan khas Palembang", [60] = "Terbuat dari daging ikan", [30] = "Dimakan pakai kuah cuko" } },
		{ Word = "Martabak", Clues = { [120] = "Jajanan malam", [60] = "Ada yang manis ada yang telur", [30] = "Terang bulan" } },
		{ Word = "Pizza", Clues = { [120] = "Makanan dari Italia", [60] = "Bentuknya bundar", [30] = "Dipotong segitiga" } },
		{ Word = "Burger", Clues = { [120] = "Makanan cepat saji", [60] = "Daging diapit roti", [30] = "Ada di McD atau Burger King" } },
		{ Word = "Sushi", Clues = { [120] = "Makanan dari Jepang", [60] = "Bahan dasarnya nasi", [30] = "Ada ikan mentahnya" } },
		{ Word = "Ramen", Clues = { [120] = "Makanan dari Jepang", [60] = "Berbentuk mie berkuah", [30] = "Sering ada di anime" } },
		{ Word = "Pasta", Clues = { [120] = "Makanan dari Italia", [60] = "Salah satunya adalah spaghetti", [30] = "Bisa dimasak carbonara" } },
		{ Word = "Steak", Clues = { [120] = "Makanan ala barat", [60] = "Terbuat dari daging utuh", [30] = "Bisa dimasak medium rare" } },
		{ Word = "Salad", Clues = { [120] = "Makanan sehat", [60] = "Isinya sayur atau buah", [30] = "Disiram mayones" } },
		{ Word = "Sandwich", Clues = { [120] = "Makanan simpel", [60] = "Roti lapis", [30] = "Biasa untuk bekal" } },
		{ Word = "Taco", Clues = { [120] = "Makanan dari Meksiko", [60] = "Kulitnya keras (tortilla)", [30] = "Isinya daging dan sayur" } },
		{ Word = "Ketoprak", Clues = { [120] = "Makanan bumbu kacang", [60] = "Ada tahu dan toge", [30] = "Pakai bihun" } },
		{ Word = "Pecel", Clues = { [120] = "Sayuran rebus", [60] = "Bumbu kacang", [30] = "Sering dimakan pakai rempeyek" } },
		{ Word = "Seblak", Clues = { [120] = "Jajanan pedas", [60] = "Berkuah kencur", [30] = "Isinya kerupuk basah" } },
		{ Word = "Cilok", Clues = { [120] = "Jajanan anak sekolah", [60] = "Dari tepung kanji", [30] = "Aci dicolok" } },
		{ Word = "Cireng", Clues = { [120] = "Jajanan gorengan", [60] = "Dari tepung kanji", [30] = "Aci digoreng" } },
		{ Word = "Batakor", Clues = { [120] = "Jajanan Bandung", [60] = "Digoreng lalu bumbu kacang", [30] = "Baso tahu goreng" } },
		{ Word = "Siomay", Clues = { [120] = "Jajanan bumbu kacang", [60] = "Ada kol dan kentang", [30] = "Dikukus" } },
		{ Word = "Opor", Clues = { [120] = "Masakan ayam", [60] = "Kuahnya bersantan", [30] = "Sering ada saat Lebaran" } },
		{ Word = "Ketupat", Clues = { [120] = "Pengganti nasi", [60] = "Dibungkus daun kelapa", [30] = "Khas Lebaran" } },
		{ Word = "Lontong", Clues = { [120] = "Pengganti nasi", [60] = "Bentuknya lonjong panjang", [30] = "Dibungkus daun pisang" } },
		{ Word = "Nastar", Clues = { [120] = "Kue kering", [60] = "Sering ada saat Lebaran", [30] = "Isinya selai nanas" } },
		{ Word = "Kastengel", Clues = { [120] = "Kue kering", [60] = "Bentuknya persegi panjang", [30] = "Terbuat dari keju" } },
		{ Word = "Putri Salju", Clues = { [120] = "Kue kering", [60] = "Berbentuk bulan sabit", [30] = "Ditaburi gula halus" } },
		{ Word = "Bubur Ayam", Clues = { [120] = "Sarapan pagi", [60] = "Teksturnya lembek", [30] = "Ada tim diaduk dan tidak diaduk" } },
		{ Word = "Sop Buntut", Clues = { [120] = "Masakan berkuah", [60] = "Ada wortel dan kentang", [30] = "Terbuat dari ekor sapi" } },
		{ Word = "Capcay", Clues = { [120] = "Masakan tumis", [60] = "Berisi banyak jenis", [30] = "Sayur campur khas oriental" } },
		{ Word = "Fuyunghai", Clues = { [120] = "Masakan oriental", [60] = "Berbahan dasar telur", [30] = "Pakai saus asam manis" } },
		{ Word = "Kebab", Clues = { [120] = "Makanan Timur Tengah", [60] = "Dagingnya dipanggang vertikal", [30] = "Digulung dengan tortila" } },
		{ Word = "Nugget", Clues = { [120] = "Makanan instan", [60] = "Biasanya dari ayam", [30] = "Digoreng renyah" } },
		{ Word = "Sosis", Clues = { [120] = "Daging olahan", [60] = "Bentuknya memanjang", [30] = "Bisa dibakar atau digoreng" } }
	},
	Benda = {
		{ Word = "Meja", Clues = { [120] = "Perabot rumah tangga", [60] = "Punya permukaan datar", [30] = "Pasangannya kursi" } },
		{ Word = "Kursi", Clues = { [120] = "Perabot rumah tangga", [60] = "Ada kakinya", [30] = "Tempat untuk duduk" } },
		{ Word = "Lemari", Clues = { [120] = "Perabot rumah tangga", [60] = "Punya pintu", [30] = "Untuk menyimpan baju" } },
		{ Word = "Televisi", Clues = { [120] = "Alat elektronik", [60] = "Bisa menampilkan gambar gerak", [30] = "Untuk menonton siaran" } },
		{ Word = "Kulkas", Clues = { [120] = "Alat elektronik", [60] = "Dicolok ke listrik", [30] = "Untuk mendinginkan makanan" } },
		{ Word = "Kipas Angin", Clues = { [120] = "Alat elektronik", [60] = "Bisa berputar", [30] = "Membuat udara lebih sejuk" } },
		{ Word = "AC", Clues = { [120] = "Alat elektronik rumah", [60] = "Lebih dingin dari kipas", [30] = "Air Conditioner" } },
		{ Word = "Setrika", Clues = { [120] = "Alat listrik", [60] = "Bisa menjadi panas", [30] = "Untuk merapikan baju" } },
		{ Word = "Sapu", Clues = { [120] = "Alat kebersihan", [60] = "Ada yang dari ijuk", [30] = "Untuk membersihkan lantai" } },
		{ Word = "Pel", Clues = { [120] = "Alat kebersihan", [60] = "Dipakai setelah menyapu", [30] = "Menggunakan air" } },
		{ Word = "Kemoceng", Clues = { [120] = "Alat kebersihan", [60] = "Bisa dari bulu ayam", [30] = "Untuk membersihkan debu" } },
		{ Word = "Pisau", Clues = { [120] = "Alat dapur", [60] = "Ujungnya tajam", [30] = "Untuk memotong" } },
		{ Word = "Piring", Clues = { [120] = "Alat makan", [60] = "Bentuknya bundar datar", [30] = "Tempat menaruh lauk dan nasi" } },
		{ Word = "Gelas", Clues = { [120] = "Alat makan", [60] = "Bentuknya tabung", [30] = "Tempat menaruh air minum" } },
		{ Word = "Sendok", Clues = { [120] = "Alat makan", [60] = "Bentuknya cekung", [30] = "Untuk menyuap makanan berkuah" } },
		{ Word = "Garpu", Clues = { [120] = "Alat makan", [60] = "Punya gigi-gigi tajam", [30] = "Pasangannya sendok" } },
		{ Word = "Buku", Clues = { [120] = "Alat sekolah", [60] = "Banyak halamannya", [30] = "Untuk dibaca atau ditulis" } },
		{ Word = "Pensil", Clues = { [120] = "Alat tulis", [60] = "Bisa diraut", [30] = "Tulisannya bisa dihapus" } },
		{ Word = "Pulpen", Clues = { [120] = "Alat tulis", [60] = "Menggunakan tinta", [30] = "Tulisannya susah dihapus" } },
		{ Word = "Penghapus", Clues = { [120] = "Alat tulis", [60] = "Dari karet", [30] = "Untuk menghilangkan tulisan pensil" } },
		{ Word = "Sepatu", Clues = { [120] = "Barang yang dipakai", [60] = "Ada tali atau perekatnya", [30] = "Dipakai di kaki" } },
		{ Word = "Kaus Kaki", Clues = { [120] = "Barang dari kain", [60] = "Melindungi dari lecet", [30] = "Dipakai sebelum sepatu" } },
		{ Word = "Topi", Clues = { [120] = "Barang aksesoris", [60] = "Melindungi dari panas matahari", [30] = "Dipakai di kepala" } },
		{ Word = "Payung", Clues = { [120] = "Barang pelindung", [60] = "Bisa dilipat", [30] = "Dipakai saat hujan" } },
		{ Word = "Kacamata", Clues = { [120] = "Aksesoris", [60] = "Punya lensa", [30] = "Membantu penglihatan" } },
		{ Word = "Jam Tangan", Clues = { [120] = "Aksesoris elektronik/mekanik", [60] = "Ada jarum atau angkanya", [30] = "Dipakai di pergelangan tangan" } },
		{ Word = "Tas", Clues = { [120] = "Barang bawaan", [60] = "Ada yang bentuknya ransel", [30] = "Untuk menyimpan barang" } },
		{ Word = "Handphone", Clues = { [120] = "Alat elektronik genggam", [60] = "Punya layar sentuh", [30] = "Untuk komunikasi" } },
		{ Word = "Laptop", Clues = { [120] = "Alat elektronik portabel", [60] = "Bisa dilipat", [30] = "Komputer yang bisa dibawa" } },
		{ Word = "Kamera", Clues = { [120] = "Alat elektronik", [60] = "Ada lensanya", [30] = "Untuk mengambil foto" } },
		{ Word = "Gitar", Clues = { [120] = "Alat musik", [60] = "Ada senarnya", [30] = "Dimainkan dengan cara dipetik" } },
		{ Word = "Piano", Clues = { [120] = "Alat musik", [60] = "Punya tuts hitam putih", [30] = "Dimainkan dengan cara ditekan" } },
		{ Word = "Gunting", Clues = { [120] = "Alat potong", [60] = "Punya dua sisi tajam", [30] = "Untuk memotong kertas" } },
		{ Word = "Lem", Clues = { [120] = "Benda cair atau padat", [60] = "Lengket", [30] = "Untuk menempelkan sesuatu" } },
		{ Word = "Sisir", Clues = { [120] = "Alat perawatan diri", [60] = "Punya banyak gigi", [30] = "Untuk merapikan rambut" } },
		{ Word = "Cermin", Clues = { [120] = "Benda memantul", [60] = "Terbuat dari kaca", [30] = "Untuk melihat diri sendiri" } },
		{ Word = "Sabun", Clues = { [120] = "Barang kebersihan", [60] = "Berbusa", [30] = "Dipakai saat mandi" } },
		{ Word = "Sikat Gigi", Clues = { [120] = "Alat kebersihan", [60] = "Ditambah odol", [30] = "Untuk membersihkan mulut" } },
		{ Word = "Bantal", Clues = { [120] = "Perlengkapan tidur", [60] = "Empuk", [30] = "Untuk menyangga kepala" } },
		{ Word = "Selimut", Clues = { [120] = "Perlengkapan tidur", [60] = "Bentuknya lembaran kain besar", [30] = "Untuk menutupi badan saat dingin" } }
	},
	Profesi = {
		{ Word = "Dokter", Clues = { [120] = "Bekerja di rumah sakit", [60] = "Memakai jas putih", [30] = "Menyembuhkan orang sakit" } },
		{ Word = "Guru", Clues = { [120] = "Bekerja di sekolah", [60] = "Menjelaskan materi", [30] = "Mendidik murid" } },
		{ Word = "Polisi", Clues = { [120] = "Aparat negara", [60] = "Seragamnya cokelat", [30] = "Menangkap penjahat" } },
		{ Word = "Tentara", Clues = { [120] = "Aparat negara", [60] = "Seragam loreng", [30] = "Menjaga keamanan negara" } },
		{ Word = "Pilot", Clues = { [120] = "Bekerja di udara", [60] = "Ditemani pramugari", [30] = "Mengemudikan pesawat" } },
		{ Word = "Masinis", Clues = { [120] = "Bekerja di darat", [60] = "Jalurnya memakai rel", [30] = "Mengemudikan kereta api" } },
		{ Word = "Nahkoda", Clues = { [120] = "Bekerja di laut", [60] = "Memimpin kru pelaut", [30] = "Mengemudikan kapal" } },
		{ Word = "Sopir", Clues = { [120] = "Pekerjaan berkendara", [60] = "Membawa penumpang atau barang", [30] = "Mengemudikan mobil/bus/truk" } },
		{ Word = "Koki", Clues = { [120] = "Bekerja di dapur", [60] = "Memakai topi tinggi putih", [30] = "Pekerjaannya memasak" } },
		{ Word = "Arsitek", Clues = { [120] = "Pekerjaan desain", [60] = "Menggambar denah", [30] = "Merancang bangunan" } },
		{ Word = "Insinyur", Clues = { [120] = "Pekerjaan teknis", [60] = "Sering memakai helm proyek", [30] = "Membangun jembatan/gedung" } },
		{ Word = "Programmer", Clues = { [120] = "Pekerjaan IT", [60] = "Mengetik banyak kode", [30] = "Membuat aplikasi atau web" } },
		{ Word = "Desainer", Clues = { [120] = "Pekerjaan kreatif", [60] = "Suka menggambar", [30] = "Merancang baju atau logo" } },
		{ Word = "Aktor", Clues = { [120] = "Pekerjaan di dunia hiburan", [60] = "Sering masuk TV", [30] = "Berakting di film" } },
		{ Word = "Penyanyi", Clues = { [120] = "Pekerjaan di dunia hiburan", [60] = "Menggunakan mikrofon", [30] = "Membawakan lagu" } },
		{ Word = "Atlet", Clues = { [120] = "Pekerjaan fisik", [60] = "Sering berlatih keras", [30] = "Bertanding olahraga" } },
		{ Word = "Petani", Clues = { [120] = "Pekerjaan di desa", [60] = "Sering memakai caping", [30] = "Menanam padi di sawah" } },
		{ Word = "Nelayan", Clues = { [120] = "Pekerjaan di pesisir", [60] = "Membawa jaring", [30] = "Mencari ikan di laut" } },
		{ Word = "Mekanik", Clues = { [120] = "Bekerja di bengkel", [60] = "Tangannya sering kena oli", [30] = "Memperbaiki mesin kendaraan" } },
		{ Word = "Tukang", Clues = { [120] = "Pekerjaan kasar", [60] = "Membawa palu dan paku", [30] = "Memperbaiki atau membangun rumah" } },
		{ Word = "Pemadam Kebakaran", Clues = { [120] = "Profesi penyelamat", [60] = "Membawa selang air besar", [30] = "Memadamkan api" } },
		{ Word = "Hakim", Clues = { [120] = "Profesi di pengadilan", [60] = "Memakai toga", [30] = "Mengetuk palu vonis" } },
		{ Word = "Pengacara", Clues = { [120] = "Profesi di bidang hukum", [60] = "Membela klien", [30] = "Berdebat di pengadilan" } },
		{ Word = "Jaksa", Clues = { [120] = "Profesi di bidang hukum", [60] = "Menuntut tersangka", [30] = "Bekerja untuk negara" } },
		{ Word = "Perawat", Clues = { [120] = "Bekerja di rumah sakit", [60] = "Membantu dokter", [30] = "Menjaga pasien" } },
		{ Word = "Apoteker", Clues = { [120] = "Bekerja di bidang kesehatan", [60] = "Tahu banyak tentang kimia", [30] = "Meracik obat" } },
		{ Word = "Wartawan", Clues = { [120] = "Profesi media", [60] = "Membawa kamera dan mic", [30] = "Mencari berita" } },
		{ Word = "Penulis", Clues = { [120] = "Profesi literasi", [60] = "Membuat naskah atau cerita", [30] = "Menghasilkan buku" } },
		{ Word = "Fotografer", Clues = { [120] = "Profesi visual", [60] = "Paham soal lensa dan cahaya", [30] = "Mengambil gambar jepretan" } },
		{ Word = "Kasir", Clues = { [120] = "Pekerjaan di minimarket", [60] = "Memegang mesin scan", [30] = "Menerima uang pembayaran" } },
		{ Word = "Satpam", Clues = { [120] = "Profesi keamanan", [60] = "Bekerja menjaga gedung/bank", [30] = "Security" } },
		{ Word = "Pramugari", Clues = { [120] = "Bekerja di udara", [60] = "Melayani penumpang terbang", [30] = "Wanita di pesawat" } },
		{ Word = "Kurir", Clues = { [120] = "Profesi jalanan", [60] = "Membawa banyak paket", [30] = "Sering teriak paket!" } },
		{ Word = "Tukang Cukur", Clues = { [120] = "Pekerjaan jasa", [60] = "Memegang gunting dan sisir", [30] = "Merapikan rambut" } },
		{ Word = "Pramusaji", Clues = { [120] = "Bekerja di restoran", [60] = "Membawa nampan", [30] = "Mengantarkan makanan ke meja" } },
		{ Word = "Presiden", Clues = { [120] = "Profesi politik", [60] = "Pemimpin tertinggi eksekutif", [30] = "Kepala Negara" } },
		{ Word = "Menteri", Clues = { [120] = "Profesi politik", [60] = "Membantu presiden", [30] = "Memimpin departemen pemerintah" } },
		{ Word = "Gubernur", Clues = { [120] = "Profesi politik", [60] = "Pemimpin daerah", [30] = "Memimpin sebuah provinsi" } },
		{ Word = "Wali Kota", Clues = { [120] = "Profesi politik", [60] = "Pemimpin daerah tingkat dua", [30] = "Memimpin sebuah kota" } },
		{ Word = "Dosen", Clues = { [120] = "Tenaga pendidik", [60] = "Memberikan tugas makalah", [30] = "Mengajar mahasiswa di kampus" } }
	},
	Tempat = {
		{ Word = "Sekolah", Clues = { [120] = "Fasilitas umum", [60] = "Banyak murid", [30] = "Tempat untuk belajar" } },
		{ Word = "Rumah Sakit", Clues = { [120] = "Fasilitas kesehatan", [60] = "Tempat dokter bekerja", [30] = "Tempat orang sakit dirawat" } },
		{ Word = "Kantor Polisi", Clues = { [120] = "Fasilitas negara", [60] = "Ada sel tahanan", [30] = "Tempat melapor kejahatan" } },
		{ Word = "Bandara", Clues = { [120] = "Infrastruktur transportasi", [60] = "Sangat luas", [30] = "Tempat pesawat lepas landas" } },
		{ Word = "Stasiun", Clues = { [120] = "Infrastruktur transportasi", [60] = "Ada banyak rel", [30] = "Tempat berhenti kereta api" } },
		{ Word = "Terminal", Clues = { [120] = "Infrastruktur transportasi darat", [60] = "Ada ruang tunggu", [30] = "Tempat berhenti bus antar kota" } },
		{ Word = "Pelabuhan", Clues = { [120] = "Infrastruktur transportasi laut", [60] = "Ada dermaga", [30] = "Tempat bersandar kapal" } },
		{ Word = "Mall", Clues = { [120] = "Tempat komersial", [60] = "Banyak toko dan AC", [30] = "Pusat perbelanjaan besar" } },
		{ Word = "Pasar", Clues = { [120] = "Tempat jual beli", [60] = "Bisa tawar menawar", [30] = "Tempat membeli sayur segar" } },
		{ Word = "Restoran", Clues = { [120] = "Tempat komersial", [60] = "Ada buku menu", [30] = "Tempat untuk makan" } },
		{ Word = "Kafe", Clues = { [120] = "Tempat nongkrong", [60] = "Banyak anak muda", [30] = "Tempat minum kopi" } },
		{ Word = "Hotel", Clues = { [120] = "Tempat komersial", [60] = "Ada resepsionis", [30] = "Tempat untuk menginap" } },
		{ Word = "Museum", Clues = { [120] = "Fasilitas edukasi", [60] = "Ada pemandu", [30] = "Tempat melihat benda bersejarah" } },
		{ Word = "Perpustakaan", Clues = { [120] = "Fasilitas umum", [60] = "Harus tenang", [30] = "Tempat membaca atau pinjam buku" } },
		{ Word = "Taman", Clues = { [120] = "Fasilitas publik", [60] = "Banyak pepohonan", [30] = "Tempat bermain anak-anak di luar" } },
		{ Word = "Pantai", Clues = { [120] = "Wisata alam", [60] = "Ada pasir dan ombak", [30] = "Batas antara darat dan laut" } },
		{ Word = "Gunung", Clues = { [120] = "Wisata alam", [60] = "Bentuknya menjulang tinggi", [30] = "Tempat untuk mendaki" } },
		{ Word = "Hutan", Clues = { [120] = "Alam bebas", [60] = "Banyak pohon lebat", [30] = "Habitat hewan buas" } },
		{ Word = "Sungai", Clues = { [120] = "Alam berair", [60] = "Airnya mengalir panjang", [30] = "Bermuara ke laut" } },
		{ Word = "Danau", Clues = { [120] = "Alam berair", [60] = "Genangan air sangat luas", [30] = "Airnya tenang di tengah daratan" } },
		{ Word = "Laut", Clues = { [120] = "Alam berair sangat luas", [60] = "Airnya asin", [30] = "Tempat ikan paus berenang" } },
		{ Word = "Pulau", Clues = { [120] = "Daratan", [60] = "Dikelilingi lautan", [30] = "Indonesia punya belasan ribu" } },
		{ Word = "Gua", Clues = { [120] = "Alam bentukan batu", [60] = "Sangat gelap di dalam", [30] = "Tempat tinggal kelelawar" } },
		{ Word = "Air Terjun", Clues = { [120] = "Wisata alam", [60] = "Suaranya gemuruh", [30] = "Air yang jatuh dari ketinggian" } },
		{ Word = "Gurun", Clues = { [120] = "Alam yang gersang", [60] = "Sangat panas", [30] = "Dipenuhi pasir sejauh mata memandang" } },
		{ Word = "Bank", Clues = { [120] = "Tempat komersial", [60] = "Ada mesin ATM", [30] = "Tempat menyimpan uang" } },
		{ Word = "Apotek", Clues = { [120] = "Fasilitas kesehatan", [60] = "Ada lambang palang hijau", [30] = "Tempat membeli obat" } },
		{ Word = "Pabrik", Clues = { [120] = "Fasilitas industri", [60] = "Banyak mesin besar", [30] = "Tempat memproduksi barang" } },
		{ Word = "Gedung Bioskop", Clues = { [120] = "Tempat hiburan", [60] = "Jual popcorn", [30] = "Tempat menonton film layar lebar" } },
		{ Word = "Sawah", Clues = { [120] = "Lahan pertanian", [60] = "Berlumpur", [30] = "Tempat petani menanam padi" } },
		{ Word = "Kebun Binatang", Clues = { [120] = "Tempat wisata", [60] = "Ada banyak kandang", [30] = "Tempat melihat berbagai hewan" } },
		{ Word = "Stadion", Clues = { [120] = "Bangunan besar", [60] = "Punya lapangan rumput luas", [30] = "Tempat pertandingan sepak bola" } },
		{ Word = "Masjid", Clues = { [120] = "Tempat ibadah", [60] = "Ada kubahnya", [30] = "Untuk umat Islam" } },
		{ Word = "Gereja", Clues = { [120] = "Tempat ibadah", [60] = "Ada tanda salib", [30] = "Untuk umat Kristen" } },
		{ Word = "Vihara", Clues = { [120] = "Tempat ibadah", [60] = "Ada patung Buddha", [30] = "Untuk umat Buddha" } },
		{ Word = "Pura", Clues = { [120] = "Tempat ibadah", [60] = "Banyak di Bali", [30] = "Untuk umat Hindu" } },
		{ Word = "Kuburan", Clues = { [120] = "Tempat umum", [60] = "Banyak batu nisan", [30] = "Tempat pemakaman orang meninggal" } },
		{ Word = "Kolam Renang", Clues = { [120] = "Fasilitas rekreasi", [60] = "Harus pakai baju khusus", [30] = "Banyak airnya" } },
		{ Word = "Bengkel", Clues = { [120] = "Tempat jasa", [60] = "Banyak oli dan kunci pas", [30] = "Tempat servis motor atau mobil" } },
		{ Word = "Salon", Clues = { [120] = "Tempat jasa", [60] = "Banyak kaca besar", [30] = "Tempat potong rambut" } }
	}
 }

 return Config
```

### B. Game_Manager (ModuleScript)
Buat `ModuleScript` bernama `Game_Manager` di dalam folder `TebakYukSystem` dan *paste* kode berikut:

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local TebakYukSystem = ReplicatedStorage:WaitForChild("TebakYukSystem")
local Config = require(TebakYukSystem:WaitForChild("Config_Module"))

local Station_Controller = require(TebakYukSystem:WaitForChild("Station_Controller"))

local Game_Manager = {}
Game_Manager.Stations = {}

function Game_Manager:Initialize()
	print("[Tebak Yuk] Menginisialisasi Game_Manager...")

	if not self:_ValidateConfig() then
		warn("[Tebak Yuk] Config tidak valid, inisialisasi dihentikan.")
		return
	end

	self:_CreateRemoteEvents()
	self:_DetectStations()

	-- Listener untuk disconnect global
	Players.PlayerRemoving:Connect(function(player)
		self:OnPlayerRemoving(player)
	end)

	print("[Tebak Yuk] Sistem berhasil diinisialisasi.")
end

function Game_Manager:_ValidateConfig()
	if not Config.Word_Database then return false end

	for category, words in pairs(Config.Word_Database) do
		if type(words) ~= "table" or #words < 20 then
			warn("[Tebak Yuk] Kategori", category, "tidak valid atau kata kurang dari 20.")
			return false
		end
	end

	return true
end

function Game_Manager:_CreateRemoteEvents()
	local folder = ReplicatedStorage:FindFirstChild("GameRemotes")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "GameRemotes"
		folder.Parent = ReplicatedStorage
	end

	local events = {"StartRound", "AskQuestion", "SendAnswer", "EndRound", "UpdateUI", "UpdateClue"}
	for _, eventName in ipairs(events) do
		if not folder:FindFirstChild(eventName) then
			local remoteEvent = Instance.new("RemoteEvent")
			remoteEvent.Name = eventName
			remoteEvent.Parent = folder
		end
	end
end

function Game_Manager:GetRemoteEvent(eventName)
	local folder = ReplicatedStorage:FindFirstChild("GameRemotes")
	if folder then
		return folder:FindFirstChild(eventName)
	end
	return nil
end

function Game_Manager:_DetectStations()
	local allStations = Workspace:FindFirstChild("AllStations")
	if not allStations then
		warn("[Tebak Yuk] Folder Workspace/AllStations tidak ditemukan. Harap pastikan folder dan Model Station sudah diletakkan sesuai struktur.")
		return
	end

	for _, stationModel in ipairs(allStations:GetChildren()) do
		if stationModel:IsA("Model") then
			local controller = Station_Controller.new(stationModel, self)
			table.insert(self.Stations, controller)
			controller:Start()
		end
	end
end

function Game_Manager:OnPlayerRemoving(player)
	for _, controller in ipairs(self.Stations) do
		if controller.Session_State and controller.Session_State.IsActive then
			if controller.Session_State.Penebak == player or controller.Session_State.Instruktur == player then
				controller:OnPlayerDisconnect(player)
			end
		end
	end
end

return Game_Manager
```

### C. Station_Controller (ModuleScript)
Buat `ModuleScript` bernama `Station_Controller` di dalam folder `TebakYukSystem` dan *paste* kode berikut:

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Config = require(script.Parent:WaitForChild("Config_Module"))

local Station_Controller = {}
Station_Controller.__index = Station_Controller

function Station_Controller.new(stationModel, gameManager)
	local self = setmetatable({}, Station_Controller)

	self.Model = stationModel
	self.GameManager = gameManager

	-- Component cache
	self.SeatA = self.Model:FindFirstChild("SeatA")
	self.SeatB = self.Model:FindFirstChild("SeatB")

	-- UI Boards (menggunakan cache untuk textlabel)
	self.StatusLabel = self:_GetTextLabelFromBoard("StatusBoard")
	self.PenebakLabel = self:_GetTextLabelFromBoard("Penebak")
	self.PenjawabLabel = self:_GetTextLabelFromBoard("Penjawab")
	self.KategoriLabel = self:_GetTextLabelFromBoard("Kategori")

	-- Sounds
	self.Sounds = {}
	-- Gunakan parameter true untuk mencari rekursif
	self.Sounds.Yes = self.Model:FindFirstChild("SoundYes", true)
	self.Sounds.No = self.Model:FindFirstChild("SoundNo", true)
	self.Sounds.Maybe = self.Model:FindFirstChild("SoundMaybe", true)
	self.Sounds.Win = self.Model:FindFirstChild("SoundWin", true)
	self.Sounds.Lose = self.Model:FindFirstChild("SoundLose", true)

	-- Adjust volume
	for _, sound in pairs(self.Sounds) do
		if sound and sound:IsA("Sound") then
			sound.Volume = Config.SoundVolume
		end
	end

	-- Particles
	self.ParticleEmitter = self.Model:FindFirstChild("ParticleEmitter", true)
	if self.ParticleEmitter and self.ParticleEmitter:IsA("ParticleEmitter") then
		self.ParticleEmitter.Enabled = false
	end

	-- State
	self:_InitSessionState()

	-- Event Connections Global
	self.Connections = {}

	return self
end

function Station_Controller:_InitSessionState()
	self.Session_State = {
		IsActive = false,
		Penebak = nil,
		Instruktur = nil,
		TargetWord = "",
		Category = "",
		LetterCount = 0,
		RemainingTime = 0,
		Clues = {},
		TimerThread = nil,
		RoundConnections = {},
		RateLimitData = {},
		IsCleaningUp = false
	}
end

function Station_Controller:_GetTextLabelFromBoard(boardName)
	local board = self.Model:FindFirstChild(boardName)
	if board then
		local gui = board:FindFirstChildWhichIsA("SurfaceGui")
		if gui then
			return gui:FindFirstChildWhichIsA("TextLabel")
		end
	end
	return nil
end

function Station_Controller:Start()
	if not self.SeatA or not self.SeatB then
		warn("[Station] Tidak dapat memulai, SeatA atau SeatB hilang di", self.Model.Name)
		return
	end

	self:_UpdateStatusBoard(Config.UIText.WaitingForPlayers)

	-- Dengarkan perubahan kursi
	table.insert(self.Connections, self.SeatA:GetPropertyChangedSignal("Occupant"):Connect(function()
		self:_CheckSeats()
	end))

	table.insert(self.Connections, self.SeatB:GetPropertyChangedSignal("Occupant"):Connect(function()
		self:_CheckSeats()
	end))

	-- Pasang Remote Events
	local askEvent = self.GameManager:GetRemoteEvent("AskQuestion")
	if askEvent then
		table.insert(self.Connections, askEvent.OnServerEvent:Connect(function(player, text)
			self:_OnQuestionReceived(player, text)
		end))
	end

	local answerEvent = self.GameManager:GetRemoteEvent("SendAnswer")
	if answerEvent then
		table.insert(self.Connections, answerEvent.OnServerEvent:Connect(function(player, answerType)
			self:_OnAnswerReceived(player, answerType)
		end))
	end
end

function Station_Controller:_GetPlayerFromSeat(seat)
	if seat and seat.Occupant then
		local character = seat.Occupant.Parent
		if character then
			return Players:GetPlayerFromCharacter(character)
		end
	end
	return nil
end

function Station_Controller:_CheckSeats()
	if self.Session_State.IsActive or self.Session_State.IsCleaningUp then
		-- Cek jika ada yang lompat atau putus (Edge Case / Vunlabirility handling)
		if self.Session_State.IsActive then
			local penebak = self:_GetPlayerFromSeat(self.SeatA)
			local instruktur = self:_GetPlayerFromSeat(self.SeatB)

			if penebak ~= self.Session_State.Penebak or instruktur ~= self.Session_State.Instruktur then
				self:_OnLoseCondition("Pemain keluar")
			end
		end
		return
	end

	local playerA = self:_GetPlayerFromSeat(self.SeatA)
	local playerB = self:_GetPlayerFromSeat(self.SeatB)

	if playerA and playerB and playerA ~= playerB then
		self:_StartCountdown()
	else
		self:_UpdateStatusBoard(Config.UIText.WaitingForPlayers)
	end
end

function Station_Controller:_StartCountdown()
	if self.Session_State.IsCleaningUp or self.Session_State.IsActive then return end

	self.Session_State.IsCleaningUp = true -- Lock sementara
	self.Session_State.Penebak = self:_GetPlayerFromSeat(self.SeatA)
	self.Session_State.Instruktur = self:_GetPlayerFromSeat(self.SeatB)

	for i = Config.WaitTimeBeforeStart, 1, -1 do
		-- Pastikan masih duduk
		local pa = self:_GetPlayerFromSeat(self.SeatA)
		local pb = self:_GetPlayerFromSeat(self.SeatB)
		if pa ~= self.Session_State.Penebak or pb ~= self.Session_State.Instruktur then
			self.Session_State.IsCleaningUp = false
			self:_UpdateStatusBoard(Config.UIText.WaitingForPlayers)
			task.defer(function() self:_CheckSeats() end)
			return
		end

		self:_UpdateStatusBoard(string.format(Config.UIText.StartingIn, i))
		task.wait(1)
	end

	self:_StartRound()
end

function Station_Controller:_StartRound()
	local categories = {}
	for cat, _ in pairs(Config.Word_Database) do
		table.insert(categories, cat)
	end

	local randomCategory = categories[math.random(1, #categories)]
	local wordObjects = Config.Word_Database[randomCategory]
	local randomWordObj = wordObjects[math.random(1, #wordObjects)]
	local randomWord = randomWordObj and randomWordObj.Word or Config.DefaultWord
	local wordClues = randomWordObj and randomWordObj.Clues or {}

	self.Session_State.IsActive = true
	self.Session_State.IsCleaningUp = false
	self.Session_State.Category = randomCategory
	self.Session_State.TargetWord = randomWord
	self.Session_State.LetterCount = #randomWord
	self.Session_State.RemainingTime = Config.RoundDuration
	self.Session_State.Clues = wordClues

	-- Update Boards
	if self.KategoriLabel then self.KategoriLabel.Text = string.format(Config.UIText.Category, randomCategory) end
	if self.PenebakLabel then self.PenebakLabel.Text = self.Session_State.Penebak.Name end
	if self.PenjawabLabel then self.PenjawabLabel.Text = self.Session_State.Instruktur.Name end

	-- Beritahu Klien
	local startEvent = self.GameManager:GetRemoteEvent("StartRound")
	if startEvent then
		startEvent:FireClient(self.Session_State.Penebak, {
			Role = "Penebak",
			Category = randomCategory,
			LetterCount = self.Session_State.LetterCount
		})

		startEvent:FireClient(self.Session_State.Instruktur, {
			Role = "Instruktur",
			Category = randomCategory,
			LetterCount = self.Session_State.LetterCount,
			TargetWord = randomWord
		})
	end

	-- Mulai Timer
	self.Session_State.TimerThread = task.spawn(function()
		while self.Session_State.IsActive and self.Session_State.RemainingTime > 0 do
			local mins = math.floor(self.Session_State.RemainingTime / 60)
			local secs = self.Session_State.RemainingTime % 60
			local timeStr = string.format("%02d:%02d", mins, secs)

			self:_UpdateStatusBoard(string.format(Config.UIText.TimeRemaining, timeStr))

			-- Cek clue otomatis
			local currentClue = self.Session_State.Clues[self.Session_State.RemainingTime]
			if currentClue then
				self:_BroadcastClue(currentClue)
			end

			task.wait(1)
			self.Session_State.RemainingTime -= 1
		end

		if self.Session_State.IsActive and self.Session_State.RemainingTime <= 0 then
			self:_OnLoseCondition("Waktu Habis")
		end
	end)
end

function Station_Controller:_BroadcastClue(clueText)
	local clueEvent = self.GameManager:GetRemoteEvent("UpdateClue")
	if clueEvent then
		if self.Session_State.Penebak then
			clueEvent:FireClient(self.Session_State.Penebak, clueText)
		end
		if self.Session_State.Instruktur then
			clueEvent:FireClient(self.Session_State.Instruktur, clueText)
		end
	end
end

function Station_Controller:_RateLimitCheck(player, action)
	if not self.Session_State.RateLimitData[player] then
		self.Session_State.RateLimitData[player] = {}
	end

	local lastTime = self.Session_State.RateLimitData[player][action] or 0
	local currentTime = os.clock()

	if currentTime - lastTime < Config.MinTimeBetweenActions then
		return false
	end

	self.Session_State.RateLimitData[player][action] = currentTime
	return true
end

function Station_Controller:_ValidateRemoteCall(player, requiredRole)
	if not self.Session_State.IsActive then return false end

	if requiredRole == "Penebak" and player ~= self.Session_State.Penebak then return false end
	if requiredRole == "Instruktur" and player ~= self.Session_State.Instruktur then return false end

	-- Cek apakah karakter mereka masih hidup/valid
	local char = player.Character
	if not char or not char:FindFirstChild("Humanoid") or char.Humanoid.Health <= 0 then
		self:_OnLoseCondition("Pemain keluar")
		return false
	end

	return true
end

function Station_Controller:_OnQuestionReceived(player, question)
	if not self:_ValidateRemoteCall(player, "Penebak") then return end
	if not self:_RateLimitCheck(player, "AskQuestion") then return end

	if type(question) ~= "string" or question == "" then return end

	if #question > Config.MaxQuestionLength then
		question = string.sub(question, 1, Config.MaxQuestionLength)
	end

	if string.lower(question) == string.lower(self.Session_State.TargetWord) then
		self:_OnWinCondition()
		return
	end

	self:_UpdateStatusBoard('"' .. question .. '"')
	local updateEvent = self.GameManager:GetRemoteEvent("UpdateUI")
	if updateEvent then
		updateEvent:FireClient(self.Session_State.Instruktur, {
			UpdateType = "Question",
			Data = question
		})
	end
end

function Station_Controller:_OnAnswerReceived(player, answerType)
	if not self:_ValidateRemoteCall(player, "Instruktur") then return end
	if not self:_RateLimitCheck(player, "SendAnswer") then return end

	local validAnswers = {["Ya"] = true, ["Tidak"] = true, ["Bisa Jadi"] = true}
	if not validAnswers[answerType] then return end

	if answerType == "Ya" and self.Sounds.Yes then self.Sounds.Yes:Play()
	elseif answerType == "Tidak" and self.Sounds.No then self.Sounds.No:Play()
	elseif answerType == "Bisa Jadi" and self.Sounds.Maybe then self.Sounds.Maybe:Play() end

	self:_UpdateStatusBoard(answerType)
	local updateEvent = self.GameManager:GetRemoteEvent("UpdateUI")
	if updateEvent then
		updateEvent:FireClient(self.Session_State.Penebak, {
			UpdateType = "Answer",
			Data = answerType
		})
	end
end

function Station_Controller:_OnWinCondition()
	if not self.Session_State.IsActive then return end
	self.Session_State.IsActive = false

	if self.Sounds.Win then self.Sounds.Win:Play() end
	if self.ParticleEmitter then
		self.ParticleEmitter.Enabled = true
		task.delay(Config.ParticleDuration, function()
			if self.ParticleEmitter then self.ParticleEmitter.Enabled = false end
		end)
	end

	self:_UpdateStatusBoard(string.format(Config.UIText.WinMessage, self.Session_State.TargetWord))

	local endEvent = self.GameManager:GetRemoteEvent("EndRound")
	if endEvent then
		if self.Session_State.Penebak then endEvent:FireClient(self.Session_State.Penebak, {Result = "Win", TargetWord = self.Session_State.TargetWord}) end
		if self.Session_State.Instruktur then endEvent:FireClient(self.Session_State.Instruktur, {Result = "Win", TargetWord = self.Session_State.TargetWord}) end
	end

	self:_EndRound()
end

function Station_Controller:_OnLoseCondition(reason)
	if not self.Session_State.IsActive then return end
	self.Session_State.IsActive = false

	if self.Sounds.Lose then self.Sounds.Lose:Play() end

	if reason == "Waktu Habis" then
		self:_UpdateStatusBoard(string.format(Config.UIText.LoseMessage, self.Session_State.TargetWord))
	else
		self:_UpdateStatusBoard(Config.UIText.PlayerLeft)
	end

	local endEvent = self.GameManager:GetRemoteEvent("EndRound")
	if endEvent then
		if self.Session_State.Penebak then pcall(function() endEvent:FireClient(self.Session_State.Penebak, {Result = "Lose", Reason = reason, TargetWord = self.Session_State.TargetWord}) end) end
		if self.Session_State.Instruktur then pcall(function() endEvent:FireClient(self.Session_State.Instruktur, {Result = "Lose", Reason = reason, TargetWord = self.Session_State.TargetWord}) end) end
	end

	if reason == "Pemain keluar" then
		self:_Cleanup()
	else
		self:_EndRound()
	end
end

function Station_Controller:_EndRound()
	self.Session_State.IsCleaningUp = true
	task.delay(Config.ResultDisplayDuration, function()
		self:_Cleanup()
	end)
end

function Station_Controller:_Cleanup()
	for _, conn in ipairs(self.Session_State.RoundConnections) do
		if conn.Connected then conn:Disconnect() end
	end

	if self.Session_State.TimerThread then
		task.cancel(self.Session_State.TimerThread)
	end

	if self.SeatA.Occupant then self.SeatA.Occupant.Jump = true end
	if self.SeatB.Occupant then self.SeatB.Occupant.Jump = true end

	if self.KategoriLabel then self.KategoriLabel.Text = "Kategori" end
	if self.PenebakLabel then self.PenebakLabel.Text = "Penebak" end
	if self.PenjawabLabel then self.PenjawabLabel.Text = "Instruktur" end

	self:_InitSessionState()
	self:_UpdateStatusBoard(Config.UIText.WaitingForPlayers)
end

function Station_Controller:_UpdateStatusBoard(text)
	if self.StatusLabel then
		self.StatusLabel.Text = text
	end
end

function Station_Controller:OnPlayerDisconnect(player)
	if self.Session_State.IsActive then
		self:_OnLoseCondition("Pemain keluar")
	end
end

return Station_Controller
```

---

## 2. ServerScriptService

Di dalam `ServerScriptService`, buatlah **Script** biasa (bukan Local/Module). Beri nama **`MainServer`** dan *paste* kode ini. Script ini akan otomatis menjalankan game saat server Roblox menyala.

```lua
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TebakYukSystem = ReplicatedStorage:WaitForChild("TebakYukSystem")
local GameManager = require(TebakYukSystem:WaitForChild("Game_Manager"))

GameManager:Initialize()
```

---

## 3. StarterPlayer -> StarterPlayerScripts

Di dalam `StarterPlayerScripts` (atau folder di dalamnya), buat dua buah file:

### A. UI_Manager (ModuleScript)
Buat `ModuleScript` bernama `UI_Manager` dan *paste* kode berikut:

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local Config = require(ReplicatedStorage:WaitForChild("TebakYukSystem"):WaitForChild("Config_Module"))
local GameRemotes = ReplicatedStorage:WaitForChild("GameRemotes")

local StartRound = GameRemotes:WaitForChild("StartRound")
local AskQuestion = GameRemotes:WaitForChild("AskQuestion")
local SendAnswer = GameRemotes:WaitForChild("SendAnswer")
local EndRound = GameRemotes:WaitForChild("EndRound")
local UpdateUI = GameRemotes:WaitForChild("UpdateUI")
local UpdateClue = GameRemotes:WaitForChild("UpdateClue")

local UI_Manager = {}

function UI_Manager:Initialize()
	local screenGui = PlayerGui:WaitForChild("ScreenGui", 10)
	if not screenGui then
		warn("[Tebak Yuk UI] ScreenGui tidak ditemukan! Pastikan StarterGui disetup sesuai Explorer.md")
		return
	end

	local uiManagerFolder = screenGui:WaitForChild("UIManager", 10)
	if not uiManagerFolder then
		warn("[Tebak Yuk UI] UIManager folder tidak ditemukan di dalam ScreenGui!")
		return
	end

	self.PanelA = uiManagerFolder:WaitForChild("PanelA", 5)
	self.PanelB = uiManagerFolder:WaitForChild("PanelB", 5)

	if not self.PanelA or not self.PanelB then return end

	-- Sembunyikan semua pada awalnya
	self:_HideAllPanels()

	-- Setup Panel A (Penebak)
	self.TextBoxA = self.PanelA:FindFirstChild("TextBox", true)
	self.SendBtnA = self.PanelA:FindFirstChild("SendButton", true)
	self.LetterCountLabelA = self.PanelA:FindFirstChild("LetterCountLabel", true)
	self.ClueLabelA = self.PanelA:FindFirstChild("ClueLabel", true)

	if self.SendBtnA and self.TextBoxA then
		self.SendBtnA.MouseButton1Click:Connect(function()
			self:_OnSendQuestionClicked()
		end)
	end

	-- Setup Panel B (Instruktur)
	self.TargetWordLabelB = self.PanelB:FindFirstChild("TargetWordLabel", true)
	self.LetterCountLabelB = self.PanelB:FindFirstChild("JumlahHuruf", true)
	self.ClueButtonTextB = nil
	local clueBtn = self.PanelB:FindFirstChild("ClueButton", true)
	if clueBtn then self.ClueButtonTextB = clueBtn:FindFirstChild("Text") end

	self.YesBtn = self.PanelB:FindFirstChild("YesButton", true)
	self.NoBtn = self.PanelB:FindFirstChild("NoButton", true)
	self.MaybeBtn = self.PanelB:FindFirstChild("MaybeButton", true)

	local function bindAnswer(btn, answer)
		if btn then
			btn.MouseButton1Click:Connect(function()
				self:_OnAnswerButtonClicked(answer)
			end)
		end
	end

	bindAnswer(self.YesBtn, "Ya")
	bindAnswer(self.NoBtn, "Tidak")
	bindAnswer(self.MaybeBtn, "Bisa Jadi")

	-- Remote Events
	StartRound.OnClientEvent:Connect(function(data)
		self:_OnStartRound(data.Role, data.Category, data.LetterCount, data.TargetWord)
	end)

	EndRound.OnClientEvent:Connect(function(data)
		self:_OnEndRound(data.Result, data.TargetWord, data.Reason)
	end)

	UpdateUI.OnClientEvent:Connect(function(data)
		self:_OnUpdateUI(data.UpdateType, data.Data)
	end)

	UpdateClue.OnClientEvent:Connect(function(clueText)
		self:_OnReceiveClue(clueText)
	end)
end

function UI_Manager:_HideAllPanels()
	self.PanelA.Visible = false
	self.PanelB.Visible = false
end

function UI_Manager:_OnStartRound(role, category, letterCount, targetWord)
	-- Batalkan penutupan UI ronde sebelumnya jika ada delay
	self.CurrentEndRoundDelayID = (self.CurrentEndRoundDelayID or 0) + 1
	self:_HideAllPanels()

	-- Reset Clue texts
	if self.ClueLabelA then self.ClueLabelA.Text = "Petunjuk akan muncul di sini" end
	if self.ClueButtonTextB then self.ClueButtonTextB.Text = "Menunggu Petunjuk" end

	if role == "Penebak" then
		self.PanelA.Visible = true
		if self.LetterCountLabelA then
			self.LetterCountLabelA.Text = string.format(Config.UIText.LetterCount, letterCount)
		end
		if self.TextBoxA then
			self.TextBoxA.Text = ""
			self.TextBoxA.Interactable = true
		end
		if self.SendBtnA then self.SendBtnA.Interactable = true end

	elseif role == "Instruktur" then
		self.PanelB.Visible = true
		if self.LetterCountLabelB then
			self.LetterCountLabelB.Text = string.format(Config.UIText.LetterCount, letterCount)
		end
		if self.TargetWordLabelB then
			self.TargetWordLabelB.Text = targetWord or "???"
		end

		if self.YesBtn then self.YesBtn.Interactable = true end
		if self.NoBtn then self.NoBtn.Interactable = true end
		if self.MaybeBtn then self.MaybeBtn.Interactable = true end
	end
end

function UI_Manager:_ValidateInput(text)
	if not text or typeof(text) ~= "string" then return nil end
	text = string.match(text, "^%s*(.-)%s*$")
	if text == "" then return nil end

	if #text > Config.MaxQuestionLength then
		text = string.sub(text, 1, Config.MaxQuestionLength)
	end
	return text
end

function UI_Manager:_OnSendQuestionClicked()
	if not self.TextBoxA then return end

	local validText = self:_ValidateInput(self.TextBoxA.Text)
	if validText then
		AskQuestion:FireServer(validText)
		self.TextBoxA.Text = ""

		self.SendBtnA.Interactable = false
		task.delay(Config.MinTimeBetweenActions, function()
			if self.SendBtnA and self.PanelA.Visible then
				self.SendBtnA.Interactable = true
			end
		end)
	end
end

function UI_Manager:_OnAnswerButtonClicked(answerType)
	SendAnswer:FireServer(answerType)

	local btns = {self.YesBtn, self.NoBtn, self.MaybeBtn}
	for _, btn in ipairs(btns) do
		if btn then btn.Interactable = false end
	end

	task.delay(Config.MinTimeBetweenActions, function()
		if self.PanelB.Visible then
			for _, btn in ipairs(btns) do
				if btn then btn.Interactable = true end
			end
		end
	end)
end

function UI_Manager:_OnUpdateUI(updateType, data)
end

function UI_Manager:_OnReceiveClue(clueText)
	if self.ClueLabelA then
		self.ClueLabelA.Text = "Petunjuk: " .. clueText
	end
	if self.ClueButtonTextB then
		self.ClueButtonTextB.Text = "Petunjuk terbuka: " .. clueText
	end
end

function UI_Manager:_OnEndRound(result, targetWord, reason)
	if self.SendBtnA then self.SendBtnA.Interactable = false end
	if self.TextBoxA then self.TextBoxA.Interactable = false end

	if self.YesBtn then self.YesBtn.Interactable = false end
	if self.NoBtn then self.NoBtn.Interactable = false end
	if self.MaybeBtn then self.MaybeBtn.Interactable = false end

	self.CurrentEndRoundDelayID = (self.CurrentEndRoundDelayID or 0) + 1
	local delayID = self.CurrentEndRoundDelayID

	task.delay(Config.ResultDisplayDuration, function()
		if self.CurrentEndRoundDelayID == delayID then
			self:_HideAllPanels()
		end
	end)
end

return UI_Manager
```

### B. MainClient (LocalScript)
Buat `LocalScript` (script lokal bergambar orang) bernama `MainClient` dan *paste* kode ini:

```lua
-- Memanggil dan menjalankan UI Manager saat pemain spawn
local UI_Manager = require(script.Parent:WaitForChild("UI_Manager"))
UI_Manager:Initialize()
```

---

Sekarang sistem Anda sudah beroperasi penuh! Jika suatu saat Anda ingin menambahkan kata-kata baru, Anda cukup membukanya di file `Config_Module`.