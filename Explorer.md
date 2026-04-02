Workspace
├── AllStations (Folder)
│   └── YesNoStation (Model) -- Bisa ada banyak (seperti di gambar 5)
│       ├── MiniGameAssets (Folder)
│       │   ├── SoundMaybe (Sound)
│       │   ├── SoundNo (Sound)
│       │   ├── SoundYes (Sound)
│       │   └── DanceAnim (Animation / LocalScript?)
│       │
│       ├── SeatA (Seat) -- Kursi untuk Penebak
│       ├── SeatB (Seat) -- Kursi untuk Penjawab/Instruktur
│       ├── Union (UnionOperation) -- Bagian fisik model stasiun
│       │
│       ├── Kategori (Part)
│       │   └── SurfaceGui
│       │       └── TextLabel
│       │
│       ├── Mode (Part)
│       │   └── SurfaceGui
│       │       └── TextLabel
│       │
│       ├── Penebak (Part)
│       │   └── SurfaceGui
│       │       └── TextLabel
│       │
│       ├── Penjawab (Part)
│       │   └── SurfaceGui
│       │       └── TextLabel
│       │
│       ├── StatusBoard (Part)
│       │   └── SurfaceGui
│       │       └── TextLabel
│       │
│       ├── SoundLose (Sound)
│       ├── SoundWin (Sound)
│       ├── ParticleEmitter (ParticleEmitter)
│       └── BillboardGui (BillboardGui)
│
├── Camera
├── Terrain
└── ... (Objek lainnya)




ReplicatedStorage (Instance)
    └── GameRemotes (Folder)
    ├── GetEligiblePlayers (RemoteFunction)
    ├── AskQuestion (RemoteEvent)
    ├── CheckCustomWord (RemoteEvent)
    ├── CustomWordResult (RemoteEvent)
    ├── EndRound (RemoteEvent)
    ├── EquipChairAction (RemoteEvent)
    ├── HideTTSButton (RemoteEvent)
    ├── LocalNotification (RemoteEvent)
    ├── Notification (RemoteEvent)
    ├── Play3DSound (RemoteEvent)
    ├── PlayTTSHint (RemoteEvent)
    ├── RequestChairSync (RemoteEvent)
    ├── SendAnswer (RemoteEvent)
    ├── ShopAction (RemoteEvent)
    ├── ShowTTSButton (RemoteEvent)
    ├── StartRound (RemoteEvent)
    ├── SyncChairData (RemoteEvent)
    ├── SyncVoiceData (RemoteEvent)
    ├── ToggleSign (RemoteEvent)
    ├── UpdateClue (RemoteEvent)
    └── UpdateLook (RemoteEvent)

StarterGui [StarterGui]
└── ScreenGui [ScreenGui]
    └── UIManager [Folder]
        ├── UIPanelAB [Frame]
        ├── GreenScreen [Frame]
        ├── PanelA [Frame]
        │   ├── ClueFrame [Frame]
        │   │   ├── UIGradient [UIGradient]
        │   │   └── ClueLabel [TextLabel]
        │   ├── ShortcutFrame [Frame]
        │   │   ├── UIGradient [UIGradient]
        │   │   └── ShortcutLabel [TextLabel]
        │   ├── TextFrame [Frame]
        │   │   └── UIGradient [UIGradient]
        │   ├── AddTimeButton [TextButton]
        │   ├── RevealAllButton [TextButton]
        │   ├── RevealButton [TextButton]
        │   ├── SendButton [TextButton]
        │   │   ├── Template [Frame]
        │   │   ├── Text [TextLabel]
        │   │   └── Shine [CanvasGroup]
        │   │       └── Image [ImageLabel]
        │   ├── ShortcutButton [TextButton]
        │   │   ├── UICorner [UICorner]
        │   │   ├── UIStroke [UIStroke]
        │   │   ├── Hamburger menu icon [ImageLabel]
        │   │   ├── ImageLabel [ImageLabel]
        │   │   └── Shine [CanvasGroup]
        │   ├── TextBox [TextBox]
        │   │   ├── UICorner [UICorner]
        │   │   ├── UIStroke [UIStroke]
        │   │   └── Shine [CanvasGroup]
        │   │       ├── UICorner [UICorner]
        │   │       └── Shine [ImageLabel]
        │   ├── LetterCountLabel [TextLabel]
        │   │   └── UIStroke [UIStroke]
        │   └── Title [TextLabel]
        ├── PanelB [Frame]
        │   ├── Gacha [Frame]
        │   ├── CustomInputFrame [Frame]
        │   │   ├── CloseButton [TextButton]
        │   │   │   ├── x [TextLabel]
        │   │   │   └── Shine [CanvasGroup]
        │   │   │       ├── UICorner [UICorner]
        │   │   │       └── Shine [ImageLabel]
        │   │   ├── InputBox [TextBox]
        │   │   │   ├── UICorner [UICorner]
        │   │   │   └── UIStroke [UIStroke]
        │   │   └── SubmitButton [TextButton]
        │   │       ├── UICorner [UICorner]
        │   │       ├── UIStroke [UIStroke]
        │   │       ├── Text [TextLabel]
        │   │       └── Shine [CanvasGroup]
        │   │           ├── UICorner [UICorner]
        │   │           └── Shine [ImageLabel]
        │   ├── TargetFrame [Frame]
        │   │   ├── UIGradient [UIGradient]
        │   │   └── TargetWordLabel [TextLabel]
        │   ├── AddTimeButton [TextButton]
        │   │   ├── UICorner [UICorner]
        │   │   └── Title [TextLabel]
        │   ├── ClueButton [TextButton]
        │   │   ├── UIAspectRatioConstraint [UIAspectRatioConstraint]
        │   │   ├── UICorner [UICorner]
        │   │   ├── UIStroke [UIStroke]
        │   │   ├── Play [ImageLabel]
        │   │   ├── Text [TextLabel]
        │   │   ├── Time [TextLabel]
        │   │   └── Shine [CanvasGroup]
        │   │       ├── UICorner [UICorner]
        │   │       └── Shine [ImageLabel]
        │   ├── CustomWordButton [TextButton]
        │   │   ├── UICorner [UICorner]
        │   │   ├── UIStroke [UIStroke]
        │   │   ├── RobuxPrice [TextLabel]
        │   │   ├── Title [TextLabel]
        │   │   └── Shine [CanvasGroup]
        │   │       ├── UICorner [UICorner]
        │   │       └── Shine [ImageLabel]
        │   ├── MaybeButton [TextButton]
        │   │   ├── UIAspectRatioConstraint [UIAspectRatioConstraint]
        │   │   ├── UICorner [UICorner]
        │   │   ├── UIStroke [UIStroke]
        │   │   ├── Text [TextLabel]
        │   │   └── Shine [CanvasGroup]
        │   │       ├── UICorner [UICorner]
        │   │       └── Shine [ImageLabel]
        │   ├── NoButton [TextButton]
        │   │   ├── UIAspectRatioConstraint [UIAspectRatioConstraint]
        │   │   ├── UICorner [UICorner]
        │   │   ├── UIStroke [UIStroke]
        │   │   ├── Text [TextLabel]
        │   │   └── Shine [CanvasGroup]
        │   │       ├── UICorner [UICorner]
        │   │       └── Shine [ImageLabel]
        │   ├── YesButton [TextButton]
        │   │   ├── UIAspectRatioConstraint [UIAspectRatioConstraint]
        │   │   ├── UICorner [UICorner]
        │   │   ├── UIStroke [UIStroke]
        │   │   ├── Text [TextLabel]
        │   │   └── Shine [CanvasGroup]
        │   │       ├── UICorner [UICorner]
        │   │       └── Shine [ImageLabel]
        │   └── JumlahHuruf [TextLabel]
        │       └── UIStroke [UIStroke]
        └── SettingsFrame [Frame]
            ├── UIAspectRatioConstraint [UIAspectRatioConstraint]
            ├── UICorner [UICorner]
            ├── ScrollFrame [ScrollingFrame]
            │   ├── UIListLayout [UIListLayout]
            │   ├── BoxMusicVolume [Frame]
            │   │   ├── UICorner [UICorner]
            │   │   ├── VolumeSliderTrack [Frame]
            │   │   │   ├── UICorner [UICorner]
            │   │   │   └── VolumeSliderHandle [TextButton]
            │   │   │       └── UICorner [UICorner]
            │   │   └── Music Volume [TextLabel]
            │   ├── BoxVoiceVolume [Frame]
            │   │   ├── UICorner [UICorner]
            │   │   ├── VolumeSliderTrack [Frame]
            │   │   │   ├── UICorner [UICorner]
            │   │   │   └── VolumeSliderHandle [TextButton]
            │   │   │       └── UICorner [UICorner]
            │   │   └── Music Volume [TextLabel]
            │   └── BoxWinVolume [Frame]
            │       ├── UICorner [UICorner]
            │       ├── VolumeSliderTrack [Frame]
            │       │   ├── UICorner [UICorner]
            │       │   └── VolumeSliderHandle [TextButton]
            │       │       └── UICorner [UICorner]
            │       └── Music Volume [TextLabel]
            ├── CloseButton [TextButton]
            │   └── UICorner [UICorner]
            ├── MainIcon [ImageLabel]
            │   └── UIAspectRatioConstraint [UIAspectRatioConstraint]
            └── MainTitle [TextLabel]


StarterPlayer [StarterPlayer]
├── StarterCharacterScripts [StarterCharacterScripts]
│   └── CameraTracker [LocalScript]
└── StarterPlayerScripts [StarterPlayerScripts]
    ├── DisableResetKarakter [LocalScript]
    └── Sistem Chat Color [LocalScript]