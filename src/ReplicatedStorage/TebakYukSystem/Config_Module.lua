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
	Hewan = {
		"Gajah", "Harimau", "Jerapah", "Zebra", "Singa",
		"Beruang", "Panda", "Kanguru", "Koala", "Lumba-lumba",
		"Paus", "Hiu", "Burung Hantu", "Elang", "Pinguin",
		"Kura-kura", "Buaya", "Ular", "Kadal", "Katak"
	},
	Makanan = {
		"Nasi Goreng", "Sate", "Rendang", "Bakso", "Mie Ayam",
		"Gado-gado", "Soto", "Rawon", "Gudeg", "Pempek",
		"Martabak", "Pizza", "Burger", "Sushi", "Ramen",
		"Pasta", "Steak", "Salad", "Sandwich", "Taco"
	},
	Benda = {
		"Meja", "Kursi", "Lemari", "Televisi", "Komputer",
		"Telepon", "Jam", "Buku", "Pensil", "Penghapus",
		"Gunting", "Palu", "Obeng", "Kunci", "Lampu",
		"Kipas", "Kulkas", "Oven", "Microwave", "Payung"
	},
	Profesi = {
		"Dokter", "Guru", "Polisi", "Tentara", "Pilot",
		"Koki", "Arsitek", "Insinyur", "Programmer", "Desainer",
		"Aktor", "Penyanyi", "Atlet", "Petani", "Nelayan",
		"Sopir", "Mekanik", "Tukang", "Pemadam Kebakaran", "Hakim"
	},
	Tempat = {
		"Sekolah", "Rumah Sakit", "Kantor Polisi", "Bandara", "Stasiun",
		"Mall", "Pasar", "Restoran", "Kafe", "Hotel",
		"Museum", "Perpustakaan", "Taman", "Pantai", "Gunung",
		"Hutan", "Sungai", "Danau", "Laut", "Pulau"
	}
}

return Config
