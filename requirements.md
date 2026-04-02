# Requirements Document: Tebak Yuk Minigame System

## Introduction

Sistem minigame "Tebak Yuk" adalah permainan tebak kata berbasis dua pemain untuk Roblox yang dirancang modular dan dapat dipasang di berbagai map. Permainan melibatkan dua peran: Penebak (yang mengajukan pertanyaan) dan Instruktur (yang menjawab dengan Ya/Tidak/Bisa Jadi). Sistem ini fokus pada core gameplay tanpa monetization, dengan arsitektur yang robust untuk menangani edge cases seperti player disconnect dan timeout.

## Glossary

- **Station**: Model fisik di Workspace yang berisi dua kursi (SeatA dan SeatB) dan UI boards untuk satu sesi permainan
- **Penebak**: Pemain yang mengajukan pertanyaan untuk menebak kata target
- **Instruktur**: Pemain yang menjawab pertanyaan dengan Ya, Tidak, atau Bisa Jadi
- **Round**: Satu sesi permainan dari mulai hingga menang/kalah/timeout
- **Word_Database**: Koleksi kata-kata yang dikategorikan untuk digunakan dalam permainan
- **Game_Manager**: Server-side script yang mengelola state dan logic permainan
- **Station_Controller**: Script yang mengelola satu Station instance
- **UI_Manager**: Client-side script yang mengelola tampilan UI untuk pemain
- **Config_Module**: ModuleScript yang berisi konfigurasi game (timer, kategori, kata-kata)
- **Session_State**: Status aktif dari satu round permainan di Station
- **Player_Role**: Peran pemain dalam round (Penebak atau Instruktur)
- **Answer_Type**: Jenis jawaban yang valid (Ya, Tidak, Bisa Jadi)
- **Win_Condition**: Kondisi dimana Penebak berhasil menebak kata dengan benar
- **Lose_Condition**: Kondisi dimana waktu habis atau Penebak menyerah
- **Remote_Event**: Event untuk komunikasi client-server
- **Target_Word**: Kata yang harus ditebak oleh Penebak dalam satu round

## Requirements

### Requirement 1: Station Management

**User Story:** Sebagai developer, saya ingin sistem dapat mengelola multiple Station secara independen, sehingga banyak pemain dapat bermain secara bersamaan di map yang sama.

#### Acceptance Criteria

1. THE Game_Manager SHALL detect semua Station instances di Workspace/AllStations saat server start
2. WHEN seorang pemain duduk di SeatA atau SeatB, THE Station_Controller SHALL register pemain tersebut ke Station
3. WHEN kedua kursi terisi, THE Station_Controller SHALL menunggu 3 detik kemudian memulai Round
4. WHILE satu Round aktif di Station, THE Station_Controller SHALL mencegah pemain lain duduk di kursi tersebut
5. WHEN seorang pemain meninggalkan kursi selama Round aktif, THE Station_Controller SHALL mengakhiri Round dan reset Station
6. THE Station_Controller SHALL beroperasi independen dari Station_Controller lainnya
7. WHEN Round berakhir, THE Station_Controller SHALL reset state dan membuka kursi untuk pemain baru

### Requirement 2: Role Assignment

**User Story:** Sebagai pemain, saya ingin mendapat peran yang jelas (Penebak atau Instruktur), sehingga saya tahu apa yang harus saya lakukan.

#### Acceptance Criteria

1. WHEN Round dimulai, THE Station_Controller SHALL assign pemain di SeatA sebagai Penebak
2. WHEN Round dimulai, THE Station_Controller SHALL assign pemain di SeatB sebagai Instruktur
3. THE Station_Controller SHALL menampilkan nama Penebak di UI board "Penebak"
4. THE Station_Controller SHALL menampilkan nama Instruktur di UI board "Penjawab"
5. THE UI_Manager SHALL menampilkan PanelA hanya untuk pemain dengan Player_Role Penebak
6. THE UI_Manager SHALL menampilkan PanelB hanya untuk pemain dengan Player_Role Instruktur
7. THE UI_Manager SHALL menyembunyikan panel yang tidak sesuai dengan Player_Role pemain

### Requirement 3: Word Database System

**User Story:** Sebagai developer, saya ingin sistem database kata yang terorganisir dengan kategori, sehingga mudah menambah atau mengubah konten permainan.

#### Acceptance Criteria

1. THE Config_Module SHALL menyimpan Word_Database dalam struktur tabel dengan kategori sebagai key
2. THE Config_Module SHALL menyediakan minimal 5 kategori (Hewan, Makanan, Benda, Profesi, Tempat)
3. THE Config_Module SHALL menyimpan minimal 20 kata per kategori
4. WHEN Round dimulai, THE Station_Controller SHALL memilih kategori secara random dari Word_Database
5. WHEN kategori dipilih, THE Station_Controller SHALL memilih Target_Word secara random dari kategori tersebut
6. THE Station_Controller SHALL menampilkan kategori yang dipilih di UI board "Kategori"
7. THE Station_Controller SHALL menampilkan jumlah huruf Target_Word di UI untuk kedua pemain
8. THE Station_Controller SHALL mengirim Target_Word hanya ke client Instruktur

### Requirement 4: Question and Answer System

**User Story:** Sebagai Penebak, saya ingin mengajukan pertanyaan dan menerima jawaban dari Instruktur, sehingga saya dapat menebak kata target.

#### Acceptance Criteria

1. WHILE Round aktif, THE UI_Manager SHALL enable TextBox input untuk Penebak
2. WHEN Penebak mengetik pertanyaan dan menekan SendButton, THE UI_Manager SHALL mengirim pertanyaan via AskQuestion Remote_Event
3. THE Station_Controller SHALL menerima pertanyaan dan menampilkannya di StatusBoard
4. WHILE Round aktif, THE UI_Manager SHALL enable YesButton, NoButton, dan MaybeButton untuk Instruktur
5. WHEN Instruktur menekan salah satu button, THE UI_Manager SHALL mengirim Answer_Type via SendAnswer Remote_Event
6. THE Station_Controller SHALL menerima Answer_Type dan menampilkannya di StatusBoard
7. THE Station_Controller SHALL memainkan sound effect sesuai Answer_Type (SoundYes, SoundNo, SoundMaybe)
8. THE Station_Controller SHALL broadcast jawaban ke client Penebak untuk ditampilkan di UI

### Requirement 5: Guess Validation System

**User Story:** Sebagai Penebak, saya ingin sistem memvalidasi tebakan saya, sehingga saya tahu apakah saya menang atau salah.

#### Acceptance Criteria

1. WHEN Penebak mengirim tebakan via TextBox, THE Station_Controller SHALL membandingkan tebakan dengan Target_Word (case-insensitive)
2. IF tebakan sama dengan Target_Word, THEN THE Station_Controller SHALL trigger Win_Condition
3. IF tebakan berbeda dengan Target_Word, THEN THE Station_Controller SHALL menampilkan feedback "Salah, coba lagi" di StatusBoard
4. THE Station_Controller SHALL mengizinkan Penebak menebak berkali-kali hingga benar atau waktu habis
5. WHEN Win_Condition tercapai, THE Station_Controller SHALL menampilkan Target_Word di StatusBoard
6. WHEN Win_Condition tercapai, THE Station_Controller SHALL memainkan SoundWin dan mengaktifkan ParticleEmitter

### Requirement 6: Timer System

**User Story:** Sebagai pemain, saya ingin ada batasan waktu untuk setiap round, sehingga permainan tidak berlangsung terlalu lama.

#### Acceptance Criteria

1. THE Config_Module SHALL menyimpan default round duration (180 detik)
2. WHEN Round dimulai, THE Station_Controller SHALL memulai countdown timer
3. WHILE Round aktif, THE Station_Controller SHALL update StatusBoard setiap detik dengan sisa waktu
4. WHEN timer mencapai 0, THE Station_Controller SHALL trigger Lose_Condition
5. THE Station_Controller SHALL menampilkan format waktu MM:SS di StatusBoard
6. WHEN Lose_Condition tercapai karena timeout, THE Station_Controller SHALL menampilkan "Waktu Habis!" di StatusBoard
7. WHEN Lose_Condition tercapai, THE Station_Controller SHALL memainkan SoundLose

### Requirement 7: Round Lifecycle Management

**User Story:** Sebagai sistem, saya ingin mengelola lifecycle round dengan benar, sehingga tidak ada state corruption atau memory leak.

#### Acceptance Criteria

1. WHEN Round dimulai, THE Station_Controller SHALL create Session_State baru dengan timestamp, player references, dan Target_Word
2. WHILE Round aktif, THE Station_Controller SHALL maintain Session_State di memory
3. WHEN Win_Condition atau Lose_Condition tercapai, THE Station_Controller SHALL fire EndRound Remote_Event
4. WHEN EndRound fired, THE Station_Controller SHALL menunggu 5 detik untuk menampilkan hasil
5. WHEN delay selesai, THE Station_Controller SHALL cleanup Session_State
6. THE Station_Controller SHALL reset semua UI boards ke state default
7. THE Station_Controller SHALL disconnect semua event connections yang dibuat selama Round
8. THE Station_Controller SHALL clear player references dari Session_State
9. WHEN cleanup selesai, THE Station_Controller SHALL set Station status ke "Menunggu Pemain"

### Requirement 8: Player Disconnect Handling

**User Story:** Sebagai sistem, saya ingin menangani player disconnect dengan graceful, sehingga Station tidak stuck dalam state invalid.

#### Acceptance Criteria

1. WHEN Penebak disconnect WHILE Round aktif, THE Station_Controller SHALL immediately trigger Lose_Condition
2. WHEN Instruktur disconnect WHILE Round aktif, THE Station_Controller SHALL immediately trigger Lose_Condition
3. WHEN player disconnect, THE Station_Controller SHALL cleanup Session_State dalam 1 detik
4. THE Station_Controller SHALL menampilkan "Pemain keluar" di StatusBoard
5. WHEN cleanup selesai, THE Station_Controller SHALL reset Station ke state "Menunggu Pemain"
6. THE Game_Manager SHALL listen PlayerRemoving event dan notify semua Station_Controller yang relevan

### Requirement 9: UI State Management

**User Story:** Sebagai pemain, saya ingin UI yang responsive dan hanya menampilkan kontrol yang relevan dengan peran saya, sehingga tidak membingungkan.

#### Acceptance Criteria

1. WHEN pemain tidak duduk di Station, THE UI_Manager SHALL menyembunyikan PanelA dan PanelB
2. WHEN pemain duduk sebagai Penebak, THE UI_Manager SHALL menampilkan PanelA dan menyembunyikan PanelB
3. WHEN pemain duduk sebagai Instruktur, THE UI_Manager SHALL menampilkan PanelB dan menyembunyikan PanelA
4. WHILE Round tidak aktif, THE UI_Manager SHALL disable semua input controls
5. WHILE Round aktif, THE UI_Manager SHALL enable input controls sesuai Player_Role
6. WHEN Round berakhir, THE UI_Manager SHALL disable semua input controls
7. THE UI_Manager SHALL clear TextBox input setelah setiap pertanyaan dikirim

### Requirement 10: Configuration System

**User Story:** Sebagai developer, saya ingin sistem konfigurasi yang mudah diubah, sehingga saya dapat customize gameplay tanpa mengubah code logic.

#### Acceptance Criteria

1. THE Config_Module SHALL export tabel konfigurasi yang dapat diakses oleh semua scripts
2. THE Config_Module SHALL menyimpan RoundDuration (default: 180)
3. THE Config_Module SHALL menyimpan WaitTimeBeforeStart (default: 3)
4. THE Config_Module SHALL menyimpan ResultDisplayDuration (default: 5)
5. THE Config_Module SHALL menyimpan Word_Database dengan struktur {Category = {Word1, Word2, ...}}
6. THE Config_Module SHALL menyimpan SoundVolume settings (default: 0.5)
7. WHEN developer mengubah nilai di Config_Module, THE sistem SHALL menggunakan nilai baru tanpa perlu mengubah script lain

### Requirement 11: Remote Events Architecture

**User Story:** Sebagai developer, saya ingin arsitektur remote events yang clean dan minimal, sehingga mudah di-maintain dan tidak ada unused code.

#### Acceptance Criteria

1. THE sistem SHALL menggunakan hanya 5 Remote_Event: StartRound, AskQuestion, SendAnswer, EndRound, UpdateUI
2. THE Game_Manager SHALL create semua Remote_Event di ReplicatedStorage/GameRemotes saat server start
3. THE Station_Controller SHALL validate semua incoming remote calls untuk security
4. WHEN client mengirim remote event, THE Station_Controller SHALL verify pemain adalah participant aktif di Station
5. IF pemain bukan participant aktif, THEN THE Station_Controller SHALL ignore request
6. THE Station_Controller SHALL rate-limit AskQuestion dan SendAnswer (max 1 per detik per pemain)
7. THE sistem SHALL TIDAK menggunakan remote events untuk shop, TTS, voice, atau customization features

### Requirement 12: Modular Package Structure

**User Story:** Sebagai developer, saya ingin sistem yang modular dan portable, sehingga saya dapat copy-paste ke map lain tanpa dependency issues.

#### Acceptance Criteria

1. THE sistem SHALL dikemas dalam satu Model bernama "TebakYukSystem" di ReplicatedStorage
2. THE TebakYukSystem Model SHALL berisi: Config_Module, Game_Manager script, Station_Controller script, UI_Manager script
3. THE Station model di Workspace SHALL reference scripts dari ReplicatedStorage via require()
4. THE sistem SHALL TIDAK depend pada external assets di luar TebakYukSystem Model dan Station model
5. WHEN developer meng-copy TebakYukSystem ke game baru, THE sistem SHALL berfungsi tanpa modifikasi
6. THE Config_Module SHALL menyediakan dokumentasi inline untuk setiap setting
7. THE sistem SHALL include satu Station template model yang siap digunakan

### Requirement 13: Sound and Visual Feedback

**User Story:** Sebagai pemain, saya ingin feedback audio dan visual yang jelas, sehingga saya tahu apa yang terjadi dalam permainan.

#### Acceptance Criteria

1. WHEN Instruktur menjawab "Ya", THE Station_Controller SHALL memainkan SoundYes di Station
2. WHEN Instruktur menjawab "Tidak", THE Station_Controller SHALL memainkan SoundNo di Station
3. WHEN Instruktur menjawab "Bisa Jadi", THE Station_Controller SHALL memainkan SoundMaybe di Station
4. WHEN Win_Condition tercapai, THE Station_Controller SHALL memainkan SoundWin di Station
5. WHEN Lose_Condition tercapai, THE Station_Controller SHALL memainkan SoundLose di Station
6. WHEN Win_Condition tercapai, THE Station_Controller SHALL mengaktifkan ParticleEmitter selama 3 detik
7. THE Station_Controller SHALL memainkan semua sound dengan volume dari Config_Module

### Requirement 14: Error Handling and Validation

**User Story:** Sebagai sistem, saya ingin menangani error dan invalid input dengan robust, sehingga tidak crash atau corrupt state.

#### Acceptance Criteria

1. WHEN Station_Controller tidak menemukan required child objects, THE Station_Controller SHALL log error dan disable Station
2. WHEN Config_Module tidak memiliki Word_Database, THE Game_Manager SHALL log error dan tidak start game
3. WHEN pemain mengirim empty string sebagai pertanyaan, THE UI_Manager SHALL ignore request
4. WHEN pemain mengirim pertanyaan lebih dari 200 karakter, THE UI_Manager SHALL truncate ke 200 karakter
5. IF Target_Word tidak ditemukan di Word_Database, THEN THE Station_Controller SHALL pilih kata default "ERROR"
6. WHEN remote event dipanggil dengan invalid arguments, THE Station_Controller SHALL log warning dan ignore request
7. THE Station_Controller SHALL wrap semua game logic dalam pcall untuk catch runtime errors

### Requirement 15: Status Board Display System

**User Story:** Sebagai pemain atau spectator, saya ingin melihat status permainan di Station, sehingga saya tahu apa yang sedang terjadi.

#### Acceptance Criteria

1. WHEN Station idle, THE Station_Controller SHALL menampilkan "Menunggu Pemain" di StatusBoard
2. WHEN kedua kursi terisi, THE Station_Controller SHALL menampilkan "Memulai dalam 3..." di StatusBoard
3. WHILE Round aktif, THE Station_Controller SHALL menampilkan sisa waktu di StatusBoard
4. WHEN pertanyaan dikirim, THE Station_Controller SHALL menampilkan pertanyaan terakhir di StatusBoard
5. WHEN jawaban dikirim, THE Station_Controller SHALL menampilkan jawaban terakhir di StatusBoard
6. WHEN Win_Condition tercapai, THE Station_Controller SHALL menampilkan "Penebak Menang! Kata: [Target_Word]" di StatusBoard
7. WHEN Lose_Condition tercapai, THE Station_Controller SHALL menampilkan "Waktu Habis! Kata: [Target_Word]" di StatusBoard
8. THE Station_Controller SHALL update StatusBoard text dengan format yang readable dan centered

