# Design Document: Tebak Yuk Minigame System

## Overview

The Tebak Yuk minigame system is a modular, multiplayer word-guessing game for Roblox that supports concurrent game sessions across multiple stations. The system implements a clean client-server architecture with minimal remote events, robust state management, and comprehensive error handling.

### Core Gameplay Flow

1. Two players sit at a Station (SeatA and SeatB)
2. System assigns roles: Penebak (guesser) and Instruktur (instructor)
3. System selects a random category and target word
4. Instruktur sees the target word; Penebak sees only the category and letter count
5. Penebak asks yes/no questions; Instruktur answers with "Ya", "Tidak", or "Bisa Jadi"
6. Penebak attempts to guess the word before time runs out
7. Round ends on correct guess, timeout, or player disconnect

### Design Principles

- **Modularity**: Self-contained package that can be dropped into any Roblox game
- **Portability**: No external dependencies beyond the TebakYukSystem model
- **Robustness**: Comprehensive error handling and graceful degradation
- **Scalability**: Support for unlimited concurrent stations
- **Security**: Server-authoritative with validated remote events
- **Maintainability**: Clean separation of concerns with minimal remote events

## Architecture

### High-Level Component Diagram

```mermaid
graph TB
    subgraph "Client Layer"
        UI_Manager[UI_Manager LocalScript]
        PlayerGUI[Player GUI]
    end
    
    subgraph "Server Layer"
        Game_Manager[Game_Manager Script]
        Station_Controller[Station_Controller Script]
        Config_Module[Config_Module]
    end
    
    subgraph "Workspace"
        Station1[Station Instance 1]
        Station2[Station Instance N]
        StatusBoard[Status Board SurfaceGui]
    end
    
    subgraph "ReplicatedStorage"
        RemoteEvents[GameRemotes Folder]
        TebakYukSystem[TebakYukSystem Model]
    end
    
    UI_Manager -->|Remote Events| Station_Controller
    Station_Controller -->|Reads Config| Config_Module
    Game_Manager -->|Initializes| Station_Controller
    Game_Manager -->|Creates| RemoteEvents
    Station_Controller -->|Updates| StatusBoard
    Station_Controller -->|Updates| PlayerGUI
    Station1 -.->|Contains| Station_Controller
    Station2 -.->|Contains| Station_Controller
    TebakYukSystem -->|Contains| Config_Module
    TebakYukSystem -->|Contains| Game_Manager
```

### System Architecture Layers

**1. Configuration Layer**
- Config_Module: Centralized configuration for all game parameters
- Word_Database: Categorized word collections
- Timing parameters, sound settings, validation rules

**2. Server Management Layer**
- Game_Manager: Server initialization, station detection, global event handling
- Station_Controller: Per-station game logic, state management, round lifecycle
- Remote event validation and rate limiting

**3. Client Presentation Layer**
- UI_Manager: Role-based UI display, input handling, client-side validation
- PlayerGUI: Dynamic panels for Penebak and Instruktur roles

**4. Communication Layer**
- 5 Remote Events: StartRound, AskQuestion, SendAnswer, EndRound, UpdateUI
- Server-authoritative validation
- Rate limiting and security checks

### State Machine: Round Lifecycle

```mermaid
stateDiagram-v2
    [*] --> Idle: Server Start
    Idle --> WaitingForPlayers: Station Detected
    WaitingForPlayers --> PreparingRound: Both Seats Filled
    PreparingRound --> ActiveRound: 3 Second Countdown
    ActiveRound --> RoundEnded: Win/Lose/Disconnect
    RoundEnded --> DisplayingResults: Show Results
    DisplayingResults --> Cleanup: 5 Second Delay
    Cleanup --> WaitingForPlayers: Reset Complete
    
    ActiveRound --> ActiveRound: Question/Answer Loop
    
    note right of ActiveRound
        - Timer counting down
        - Questions being asked
        - Answers being given
        - Guesses being validated
    end note
    
    note right of RoundEnded
        Win: Correct guess
        Lose: Timeout
        Disconnect: Player left
    end note
```

### Component Interaction Flow

```mermaid
sequenceDiagram
    participant P1 as Player 1 (Penebak)
    participant P2 as Player 2 (Instruktur)
    participant UI as UI_Manager
    participant SC as Station_Controller
    participant GM as Game_Manager
    participant Config as Config_Module
    
    P1->>SC: Sits in SeatA
    P2->>SC: Sits in SeatB
    SC->>SC: Both seats filled
    SC->>Config: Get Word_Database
    Config-->>SC: Return categories & words
    SC->>SC: Select random category & word
    SC->>UI: StartRound event (roles assigned)
    UI->>P1: Show PanelA (Penebak UI)
    UI->>P2: Show PanelB (Instruktur UI) + Target Word
    
    loop Question-Answer Cycle
        P1->>UI: Types question
        UI->>SC: AskQuestion event
        SC->>SC: Validate & display on StatusBoard
        SC->>UI: UpdateUI event (broadcast question)
        P2->>UI: Clicks answer button
        UI->>SC: SendAnswer event
        SC->>SC: Play sound, update StatusBoard
        SC->>UI: UpdateUI event (broadcast answer)
    end
    
    P1->>UI: Submits guess
    UI->>SC: AskQuestion event (guess)
    SC->>SC: Validate guess
    alt Correct Guess
        SC->>SC: Trigger Win_Condition
        SC->>UI: EndRound event (win)
        SC->>SC: Play SoundWin, activate particles
    else Incorrect Guess
        SC->>UI: UpdateUI event (try again)
    end
```

## Components and Interfaces

### 1. Game_Manager (Server Script)

**Responsibilities:**
- Initialize the game system on server start
- Detect all Station instances in Workspace/AllStations
- Create remote events in ReplicatedStorage/GameRemotes
- Handle global PlayerRemoving events
- Notify relevant Station_Controllers of player disconnects

**Interface:**

```lua
-- Public Methods
function Game_Manager:Initialize()
    -- Detect stations, create remote events, setup global listeners
end

function Game_Manager:GetRemoteEvent(eventName: string): RemoteEvent
    -- Return reference to named remote event
end

function Game_Manager:OnPlayerRemoving(player: Player)
    -- Notify all stations that player has left
end

-- Internal Methods
function Game_Manager:_CreateRemoteEvents()
    -- Create: StartRound, AskQuestion, SendAnswer, EndRound, UpdateUI
end

function Game_Manager:_DetectStations()
    -- Find all Station models in Workspace/AllStations
    -- Initialize Station_Controller for each
end

function Game_Manager:_ValidateConfig(): boolean
    -- Verify Config_Module has required data
end
```

**Dependencies:**
- Config_Module (read-only)
- ReplicatedStorage (creates GameRemotes folder)
- Workspace/AllStations (reads Station models)

### 2. Station_Controller (Server Script)

**Responsibilities:**
- Manage one Station instance lifecycle
- Handle seat occupancy detection
- Assign player roles (Penebak/Instruktur)
- Select random category and target word
- Validate questions, answers, and guesses
- Manage round timer
- Update StatusBoard displays
- Handle player disconnects
- Cleanup session state

**Interface:**

```lua
-- Public Methods
function Station_Controller.new(stationModel: Model): Station_Controller
    -- Constructor: initialize station with model reference
end

function Station_Controller:Start()
    -- Begin monitoring seats and handling events
end

function Station_Controller:OnPlayerDisconnect(player: Player)
    -- Handle player leaving during active round
end

-- Internal Methods
function Station_Controller:_OnSeatOccupied(seat: Seat, player: Player)
    -- Register player to seat
end

function Station_Controller:_StartRound()
    -- Initialize Session_State, select word, assign roles, start timer
end

function Station_Controller:_OnQuestionReceived(player: Player, question: string)
    -- Validate, display, and broadcast question
end

function Station_Controller:_OnAnswerReceived(player: Player, answerType: string)
    -- Validate, play sound, display, and broadcast answer
end

function Station_Controller:_ValidateGuess(guess: string): boolean
    -- Compare guess with target word (case-insensitive)
end

function Station_Controller:_OnWinCondition()
    -- Handle correct guess: display result, play sound, trigger particles
end

function Station_Controller:_OnLoseCondition(reason: string)
    -- Handle timeout or disconnect: display result, play sound
end

function Station_Controller:_EndRound()
    -- Fire EndRound event, wait, then cleanup
end

function Station_Controller:_Cleanup()
    -- Reset state, disconnect events, clear UI, open seats
end

function Station_Controller:_UpdateStatusBoard(text: string)
    -- Update SurfaceGui text on StatusBoard
end

function Station_Controller:_UpdateTimer()
    -- Decrement timer, update display, check for timeout
end

function Station_Controller:_ValidateRemoteCall(player: Player, requiredRole: string?): boolean
    -- Verify player is active participant with correct role
end

function Station_Controller:_RateLimitCheck(player: Player, action: string): boolean
    -- Enforce max 1 action per second per player
end
```

**State Data:**

```lua
type Session_State = {
    IsActive: boolean,
    Penebak: Player?,
    Instruktur: Player?,
    TargetWord: string,
    Category: string,
    StartTime: number,
    RemainingTime: number,
    LastQuestion: string?,
    LastAnswer: string?,
    TimerThread: thread?,
    EventConnections: {RBXScriptConnection},
    RateLimitData: {[Player]: {[string]: number}}
}
```

**Dependencies:**
- Config_Module (read-only)
- Game_Manager (remote event references)
- Station Model (seats, boards, sounds, particles)

### 3. UI_Manager (LocalScript in StarterPlayer.StarterPlayerScripts)

**Responsibilities:**
- Show/hide UI panels based on player role
- Handle user input (questions, answers, guesses)
- Send validated input to server via remote events
- Update client UI based on server events
- Disable/enable controls based on round state

**Interface:**

```lua
-- Public Methods
function UI_Manager:Initialize()
    -- Setup UI references, connect to remote events
end

-- Internal Methods
function UI_Manager:_OnStartRound(role: string, category: string, letterCount: number, targetWord: string?)
    -- Show appropriate panel, display game info
end

function UI_Manager:_OnEndRound(result: string, targetWord: string)
    -- Display result, disable controls
end

function UI_Manager:_OnUpdateUI(updateType: string, data: any)
    -- Update UI elements based on server broadcast
end

function UI_Manager:_OnSendQuestionClicked()
    -- Validate input, send AskQuestion event, clear textbox
end

function UI_Manager:_OnAnswerButtonClicked(answerType: string)
    -- Send SendAnswer event with answer type
end

function UI_Manager:_ShowPanelA()
    -- Display Penebak UI (question input, guess input)
end

function UI_Manager:_ShowPanelB(targetWord: string)
    -- Display Instruktur UI (answer buttons, target word display)
end

function UI_Manager:_HideAllPanels()
    -- Hide both PanelA and PanelB
end

function UI_Manager:_ValidateInput(text: string): boolean
    -- Check for empty string, enforce 200 char limit
end

function UI_Manager:_EnableControls(role: string)
    -- Enable input controls for active round
end

function UI_Manager:_DisableControls()
    -- Disable all input controls
end
```

**Dependencies:**
- PlayerGui (UI elements)
- ReplicatedStorage/GameRemotes (remote events)

### 4. Config_Module (ModuleScript in ReplicatedStorage/TebakYukSystem)

**Responsibilities:**
- Provide centralized configuration
- Store word database with categories
- Define timing parameters
- Define sound and visual settings

**Interface:**

```lua
-- Exported Configuration Table
return {
    -- Timing Configuration
    RoundDuration = 180,              -- seconds
    WaitTimeBeforeStart = 3,          -- seconds
    ResultDisplayDuration = 5,        -- seconds
    
    -- Rate Limiting
    MinTimeBetweenActions = 1,        -- seconds
    
    -- Input Validation
    MaxQuestionLength = 200,          -- characters
    
    -- Sound Configuration
    SoundVolume = 0.5,                -- 0.0 to 1.0
    
    -- Visual Configuration
    ParticleDuration = 3,             -- seconds
    
    -- Word Database
    Word_Database = {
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
            "Kipas", "AC", "Kulkas", "Oven", "Microwave"
        },
        Profesi = {
            "Dokter", "Guru", "Polisi", "Tentara", "Pilot",
            "Koki", "Arsitek", "Insinyur", "Programmer", "Designer",
            "Aktor", "Penyanyi", "Atlet", "Petani", "Nelayan",
            "Sopir", "Mekanik", "Tukang", "Pemadam Kebakaran", "Hakim"
        },
        Tempat = {
            "Sekolah", "Rumah Sakit", "Kantor Polisi", "Bandara", "Stasiun",
            "Mall", "Pasar", "Restoran", "Cafe", "Hotel",
            "Museum", "Perpustakaan", "Taman", "Pantai", "Gunung",
            "Hutan", "Sungai", "Danau", "Laut", "Pulau"
        }
    },
    
    -- Default Values
    DefaultWord = "ERROR",            -- Fallback if word selection fails
    
    -- UI Text Templates
    UIText = {
        WaitingForPlayers = "Menunggu Pemain",
        StartingIn = "Memulai dalam %d...",
        TimeRemaining = "Waktu: %s",
        PlayerLeft = "Pemain keluar",
        WinMessage = "Penebak Menang! Kata: %s",
        LoseMessage = "Waktu Habis! Kata: %s",
        WrongGuess = "Salah, coba lagi",
        Category = "Kategori: %s",
        LetterCount = "Jumlah Huruf: %d"
    }
}
```

**Dependencies:**
- None (pure data module)

## Data Models

### Session_State Structure

```lua
type Session_State = {
    -- Round Status
    IsActive: boolean,                    -- Whether round is currently running
    StartTime: number,                    -- os.time() when round started
    RemainingTime: number,                -- Seconds remaining in round
    
    -- Player References
    Penebak: Player?,                     -- Player in guesser role
    Instruktur: Player?,                  -- Player in instructor role
    
    -- Game Data
    TargetWord: string,                   -- The word to be guessed
    Category: string,                     -- Selected category
    LetterCount: number,                  -- Number of letters in target word
    
    -- Interaction History
    LastQuestion: string?,                -- Most recent question asked
    LastAnswer: string?,                  -- Most recent answer given
    QuestionHistory: {string},            -- All questions in this round
    AnswerHistory: {string},              -- All answers in this round
    
    -- System References
    TimerThread: thread?,                 -- Coroutine running the countdown
    EventConnections: {RBXScriptConnection}, -- All connections to disconnect on cleanup
    
    -- Rate Limiting
    RateLimitData: {
        [Player]: {
            [string]: number              -- Action name -> last action timestamp
        }
    }
}
```

### Station Model Structure

```
Station (Model)
├── SeatA (Seat)
│   └── Weld (to attach player)
├── SeatB (Seat)
│   └── Weld (to attach player)
├── StatusBoard (Part)
│   └── SurfaceGui
│       └── TextLabel (for status display)
├── PenebakBoard (Part)
│   └── SurfaceGui
│       └── TextLabel (shows Penebak name)
├── PenjawabBoard (Part)
│   └── SurfaceGui
│       └── TextLabel (shows Instruktur name)
├── KategoriBoard (Part)
│   └── SurfaceGui
│       └── TextLabel (shows category)
├── Sounds (Folder)
│   ├── SoundYes (Sound)
│   ├── SoundNo (Sound)
│   ├── SoundMaybe (Sound)
│   ├── SoundWin (Sound)
│   └── SoundLose (Sound)
├── Effects (Folder)
│   └── WinParticles (ParticleEmitter in Part)
└── Station_Controller (Script)
```

### Remote Events Data Structures

**StartRound Event (Server → Client)**
```lua
{
    Role: "Penebak" | "Instruktur",
    Category: string,
    LetterCount: number,
    TargetWord: string?  -- Only sent to Instruktur
}
```

**AskQuestion Event (Client → Server)**
```lua
{
    Player: Player,
    Question: string
}
```

**SendAnswer Event (Client → Server)**
```lua
{
    Player: Player,
    AnswerType: "Ya" | "Tidak" | "Bisa Jadi"
}
```

**EndRound Event (Server → Client)**
```lua
{
    Result: "Win" | "Lose" | "Disconnect",
    TargetWord: string,
    Reason: string?  -- Optional reason for loss
}
```

**UpdateUI Event (Server → Client)**
```lua
{
    UpdateType: "Question" | "Answer" | "Status" | "Timer",
    Data: any  -- Type depends on UpdateType
}
```

### Word_Database Structure

```lua
type Word_Database = {
    [string]: {string}  -- Category name -> Array of words
}

-- Example:
{
    Hewan = {"Gajah", "Harimau", "Jerapah", ...},
    Makanan = {"Nasi Goreng", "Sate", "Rendang", ...},
    Benda = {"Meja", "Kursi", "Lemari", ...},
    Profesi = {"Dokter", "Guru", "Polisi", ...},
    Tempat = {"Sekolah", "Rumah Sakit", "Bandara", ...}
}
```

### Player Role Enumeration

```lua
type Player_Role = "Penebak" | "Instruktur"
```

### Answer Type Enumeration

```lua
type Answer_Type = "Ya" | "Tidak" | "Bisa Jadi"
```

### Round Result Enumeration

```lua
type Round_Result = "Win" | "Lose" | "Disconnect"
```


## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property Reflection

After analyzing all acceptance criteria, several redundant properties were identified and consolidated:

- Properties 2.5, 2.6, 2.7 → Consolidated into role-based UI visibility properties
- Properties 9.2, 9.3 → Redundant with 2.5, 2.6
- Properties 9.4, 9.6 → Consolidated (round end = inactive round)
- Properties 13.1-13.6 → Redundant with earlier sound/particle requirements (4.7, 5.6, 6.7)
- Properties 15.3-15.7 → Redundant with earlier display requirements
- Properties 3.1, 10.5 → Same structure requirement
- Properties 6.1, 10.2 → Same configuration value
- Properties 7.5, 7.8 → Clearing Session_State includes clearing player references
- Properties 7.9, 8.5 → Same cleanup behavior

The following properties provide unique validation value:

### Property 1: Station Detection Completeness

*For any* workspace containing N Station instances in Workspace/AllStations, the Game_Manager should detect exactly N stations at server start.

**Validates: Requirements 1.1**

### Property 2: Player Registration on Seat Occupancy

*For any* player sitting in SeatA or SeatB of a station, the Station_Controller should register that player to the station.

**Validates: Requirements 1.2**

### Property 3: Round Start Timing After Seat Fill

*For any* station where both seats become filled, the Station_Controller should wait the configured WaitTimeBeforeStart duration before starting the round.

**Validates: Requirements 1.3**

### Property 4: Seat Locking During Active Round

*For any* station with an active round, attempting to sit in either seat should be prevented for non-participants.

**Validates: Requirements 1.4**

### Property 5: Round Termination on Player Departure

*For any* active round where either player leaves their seat, the Station_Controller should immediately end the round and reset the station.

**Validates: Requirements 1.5**

### Property 6: Station Independence

*For any* two different stations, actions performed on one station should not affect the Session_State or behavior of the other station.

**Validates: Requirements 1.6**

### Property 7: State Reset After Round End

*For any* round that ends (win, lose, or disconnect), the Station_Controller should reset the Session_State and reopen seats for new players after the result display duration.

**Validates: Requirements 1.7, 7.9**

### Property 8: SeatA Player Assigned as Penebak

*For any* round start, the player occupying SeatA should be assigned the Penebak role.

**Validates: Requirements 2.1**

### Property 9: SeatB Player Assigned as Instruktur

*For any* round start, the player occupying SeatB should be assigned the Instruktur role.

**Validates: Requirements 2.2**

### Property 10: Penebak Name Display

*For any* active round with a Penebak, the Penebak's name should be displayed on the PenebakBoard.

**Validates: Requirements 2.3**

### Property 11: Instruktur Name Display

*For any* active round with an Instruktur, the Instruktur's name should be displayed on the PenjawabBoard.

**Validates: Requirements 2.4**

### Property 12: Role-Based UI Panel Visibility

*For any* player with an assigned role, only the panel corresponding to their role should be visible (PanelA for Penebak, PanelB for Instruktur), and the other panel should be hidden.

**Validates: Requirements 2.5, 2.6, 2.7, 9.2, 9.3**

### Property 13: Minimum Words Per Category

*For any* category in the Word_Database, it should contain at least 20 words.

**Validates: Requirements 3.3**

### Property 14: Category Selection from Database

*For any* round start, the selected category should exist as a key in the Word_Database.

**Validates: Requirements 3.4**

### Property 15: Target Word from Selected Category

*For any* round with a selected category, the Target_Word should be a member of that category's word array in the Word_Database.

**Validates: Requirements 3.5**

### Property 16: Category Display on Board

*For any* active round, the selected category should be displayed on the KategoriBoard.

**Validates: Requirements 3.6**

### Property 17: Letter Count Accuracy

*For any* active round, the displayed letter count should equal the actual number of letters in the Target_Word.

**Validates: Requirements 3.7**

### Property 18: Target Word Visibility Restriction

*For any* active round, the Target_Word should be sent only to the Instruktur client and not to the Penebak client.

**Validates: Requirements 3.8**

### Property 19: Penebak Input Enabled During Active Round

*For any* active round where the player is Penebak, the question TextBox should be enabled.

**Validates: Requirements 4.1**

### Property 20: Question Transmission via Remote Event

*For any* question submitted by Penebak, it should be transmitted to the server via the AskQuestion RemoteEvent.

**Validates: Requirements 4.2**

### Property 21: Question Display on StatusBoard

*For any* question received by Station_Controller, it should be displayed on the StatusBoard.

**Validates: Requirements 4.3, 15.4**

### Property 22: Instruktur Answer Buttons Enabled During Active Round

*For any* active round where the player is Instruktur, the Yes, No, and Maybe buttons should be enabled.

**Validates: Requirements 4.4**

### Property 23: Answer Transmission via Remote Event

*For any* answer button clicked by Instruktur, the corresponding Answer_Type should be transmitted via the SendAnswer RemoteEvent.

**Validates: Requirements 4.5**

### Property 24: Answer Display on StatusBoard

*For any* answer received by Station_Controller, it should be displayed on the StatusBoard.

**Validates: Requirements 4.6, 15.5**

### Property 25: Sound Effect Matches Answer Type

*For any* answer received, the Station_Controller should play the sound effect corresponding to that Answer_Type (SoundYes for "Ya", SoundNo for "Tidak", SoundMaybe for "Bisa Jadi").

**Validates: Requirements 4.7, 13.1, 13.2, 13.3**

### Property 26: Answer Broadcast to Penebak

*For any* answer given by Instruktur, the answer should be broadcast to the Penebak client for UI display.

**Validates: Requirements 4.8**

### Property 27: Case-Insensitive Guess Comparison

*For any* guess submitted by Penebak, the comparison with Target_Word should be case-insensitive (e.g., "gajah" should match "Gajah").

**Validates: Requirements 5.1**

### Property 28: Win Condition on Correct Guess

*For any* guess that matches the Target_Word (case-insensitive), the Station_Controller should trigger the Win_Condition.

**Validates: Requirements 5.2**

### Property 29: Incorrect Guess Feedback

*For any* guess that does not match the Target_Word, the Station_Controller should display "Salah, coba lagi" feedback on the StatusBoard.

**Validates: Requirements 5.3**

### Property 30: Multiple Guess Attempts Allowed

*For any* active round, the Penebak should be able to submit multiple guesses until either a correct guess or timeout occurs.

**Validates: Requirements 5.4**

### Property 31: Target Word Reveal on Win

*For any* Win_Condition, the Target_Word should be displayed on the StatusBoard.

**Validates: Requirements 5.5, 15.6**

### Property 32: Win Feedback Audio and Visual

*For any* Win_Condition, the Station_Controller should play SoundWin and activate the ParticleEmitter for the configured duration.

**Validates: Requirements 5.6, 13.4, 13.6**

### Property 33: Timer Initialization on Round Start

*For any* round start, the Station_Controller should initialize a countdown timer with the configured RoundDuration.

**Validates: Requirements 6.2**

### Property 34: Timer Display Updates

*For any* active round, the StatusBoard should display the remaining time, updated at regular intervals.

**Validates: Requirements 6.3, 15.3**

### Property 35: Lose Condition on Timer Expiration

*For any* active round where the timer reaches 0, the Station_Controller should trigger the Lose_Condition.

**Validates: Requirements 6.4**

### Property 36: Time Format MM:SS

*For any* time value displayed on the StatusBoard, it should be formatted as MM:SS (e.g., "03:00" for 180 seconds).

**Validates: Requirements 6.5**

### Property 37: Timeout Message Display

*For any* Lose_Condition triggered by timeout, the StatusBoard should display "Waktu Habis!" along with the Target_Word.

**Validates: Requirements 6.6, 15.7**

### Property 38: Lose Feedback Audio

*For any* Lose_Condition, the Station_Controller should play SoundLose.

**Validates: Requirements 6.7, 13.5**

### Property 39: Session State Creation on Round Start

*For any* round start, the Station_Controller should create a new Session_State containing timestamp, player references, Target_Word, and other required fields.

**Validates: Requirements 7.1**

### Property 40: Session State Persistence During Active Round

*For any* active round, the Session_State should exist in memory and be accessible for game logic operations.

**Validates: Requirements 7.2**

### Property 41: EndRound Event on Win or Lose

*For any* Win_Condition or Lose_Condition, the Station_Controller should fire the EndRound RemoteEvent to notify clients.

**Validates: Requirements 7.3**

### Property 42: Result Display Delay

*For any* round end, the Station_Controller should wait the configured ResultDisplayDuration before beginning cleanup.

**Validates: Requirements 7.4**

### Property 43: Session State Cleanup After Delay

*For any* round end after the result display delay, the Station_Controller should clear the Session_State including all player references.

**Validates: Requirements 7.5, 7.8**

### Property 44: UI Board Reset on Cleanup

*For any* cleanup operation, all UI boards should be reset to their default state.

**Validates: Requirements 7.6**

### Property 45: Event Connection Cleanup

*For any* round end, all event connections created during the round should be disconnected to prevent memory leaks.

**Validates: Requirements 7.7**

### Property 46: Lose Condition on Penebak Disconnect

*For any* active round where the Penebak disconnects, the Station_Controller should immediately trigger the Lose_Condition.

**Validates: Requirements 8.1**

### Property 47: Lose Condition on Instruktur Disconnect

*For any* active round where the Instruktur disconnects, the Station_Controller should immediately trigger the Lose_Condition.

**Validates: Requirements 8.2**

### Property 48: Rapid Cleanup on Disconnect

*For any* player disconnect during an active round, the Station_Controller should complete cleanup within 1 second.

**Validates: Requirements 8.3**

### Property 49: Disconnect Message Display

*For any* player disconnect during an active round, the StatusBoard should display "Pemain keluar".

**Validates: Requirements 8.4**

### Property 50: Global Disconnect Notification

*For any* player removal from the game, the Game_Manager should notify all Station_Controllers that have that player as a participant.

**Validates: Requirements 8.6**

### Property 51: UI Hidden When Not in Station

*For any* player not sitting in a station, both PanelA and PanelB should be hidden.

**Validates: Requirements 9.1**

### Property 52: Controls Disabled When Round Inactive

*For any* player in a station where the round is not active, all input controls should be disabled.

**Validates: Requirements 9.4, 9.6**

### Property 53: Controls Enabled Based on Role During Active Round

*For any* active round, input controls should be enabled according to the player's role (question input for Penebak, answer buttons for Instruktur).

**Validates: Requirements 9.5**

### Property 54: TextBox Cleared After Question Sent

*For any* question successfully sent by Penebak, the question TextBox should be cleared.

**Validates: Requirements 9.7**

### Property 55: Configuration Changes Affect Behavior

*For any* configuration value changed in Config_Module, the system should use the new value without requiring changes to other scripts.

**Validates: Requirements 10.7**

### Property 56: Remote Event Creation at Server Start

*For any* server start, the Game_Manager should create all 5 RemoteEvents (StartRound, AskQuestion, SendAnswer, EndRound, UpdateUI) in ReplicatedStorage/GameRemotes.

**Validates: Requirements 11.2**

### Property 57: Remote Call Validation

*For any* incoming remote event call, the Station_Controller should validate the call before processing.

**Validates: Requirements 11.3**

### Property 58: Active Participant Verification

*For any* remote event call from a client, the Station_Controller should verify that the player is an active participant in that station.

**Validates: Requirements 11.4**

### Property 59: Non-Participant Request Rejection

*For any* remote event call from a non-participant player, the Station_Controller should ignore the request.

**Validates: Requirements 11.5**

### Property 60: Rate Limiting on Actions

*For any* player attempting to send AskQuestion or SendAnswer events, the Station_Controller should enforce a rate limit of maximum 1 action per second.

**Validates: Requirements 11.6**

### Property 61: Station Script References via Require

*For any* Station model in Workspace, it should reference scripts from ReplicatedStorage/TebakYukSystem using require().

**Validates: Requirements 12.3**

### Property 62: Sound Volume from Configuration

*For any* sound played by the Station_Controller, it should use the SoundVolume value from Config_Module.

**Validates: Requirements 13.7**

### Property 63: Station Disabled on Missing Required Objects

*For any* Station that is missing required child objects (seats, boards, sounds), the Station_Controller should log an error and disable that station.

**Validates: Requirements 14.1**

### Property 64: Empty Question Rejection

*For any* empty string submitted as a question, the UI_Manager should ignore the request and not send it to the server.

**Validates: Requirements 14.3**

### Property 65: Question Length Truncation

*For any* question longer than 200 characters, the UI_Manager should truncate it to exactly 200 characters before sending.

**Validates: Requirements 14.4**

### Property 66: Fallback Word on Selection Failure

*For any* word selection failure where Target_Word cannot be found in Word_Database, the Station_Controller should use the default word "ERROR".

**Validates: Requirements 14.5**

### Property 67: Invalid Argument Rejection

*For any* remote event called with invalid arguments, the Station_Controller should log a warning and ignore the request.

**Validates: Requirements 14.6**

### Property 68: Error Resilience via Protected Calls

*For any* game logic operation in Station_Controller, runtime errors should be caught via pcall and should not crash the system.

**Validates: Requirements 14.7**

### Property 69: Idle Status Display

*For any* station in idle state (no active round, seats available), the StatusBoard should display "Menunggu Pemain".

**Validates: Requirements 15.1**

### Property 70: Countdown Status Display

*For any* station where both seats are filled but the round hasn't started, the StatusBoard should display a countdown message (e.g., "Memulai dalam 3...").

**Validates: Requirements 15.2**

### Property 71: StatusBoard Text Formatting

*For any* text update to the StatusBoard, the text should be formatted as readable and centered.

**Validates: Requirements 15.8**


## Error Handling

### Error Handling Strategy

The Tebak Yuk system implements a multi-layered error handling approach to ensure robustness and graceful degradation:

**1. Validation Layer**
- Input validation at client (UI_Manager) before sending to server
- Server-side validation of all remote event calls
- Configuration validation at system initialization

**2. Protected Execution Layer**
- All game logic wrapped in pcall to catch runtime errors
- Error logging without system crashes
- Automatic recovery to safe state on errors

**3. State Recovery Layer**
- Automatic cleanup on player disconnect
- Timeout mechanisms to prevent stuck states
- Station isolation to prevent cascading failures

### Error Categories and Handling

**Initialization Errors**

```lua
-- Missing Station Components
Error: Station missing required child (SeatA, SeatB, StatusBoard, etc.)
Handling: Log error, disable that specific station, continue with other stations
Recovery: Station marked as disabled, not available for gameplay

-- Missing Configuration
Error: Config_Module missing Word_Database
Handling: Log critical error, prevent game system initialization
Recovery: System does not start until configuration is fixed

-- Remote Event Creation Failure
Error: Cannot create RemoteEvents in ReplicatedStorage
Handling: Log critical error, system initialization fails
Recovery: Manual intervention required
```

**Runtime Errors**

```lua
-- Player Disconnect During Round
Error: Player leaves game while round active
Handling: Immediate Lose_Condition trigger, cleanup within 1 second
Recovery: Station resets to "Menunggu Pemain" state

-- Invalid Remote Event Call
Error: Client sends remote event with invalid arguments
Handling: Log warning, ignore request, continue normal operation
Recovery: No state change, system continues

-- Rate Limit Violation
Error: Player sends actions faster than rate limit
Handling: Silently ignore excess requests
Recovery: Accept next request after rate limit period

-- Word Selection Failure
Error: Cannot select word from Word_Database
Handling: Use fallback word "ERROR", log warning, continue round
Recovery: Round proceeds with fallback word

-- Timer Thread Failure
Error: Timer coroutine encounters error
Handling: Catch error in pcall, trigger Lose_Condition
Recovery: Round ends, station cleanup occurs
```

**Input Validation Errors**

```lua
-- Empty Question
Error: Player submits empty string as question
Handling: UI_Manager ignores, does not send to server
Recovery: No action taken, player can try again

-- Oversized Question
Error: Player submits question > 200 characters
Handling: UI_Manager truncates to 200 characters
Recovery: Truncated question sent to server

-- Non-Participant Remote Call
Error: Player not in station sends remote event
Handling: Server validates, ignores request
Recovery: No state change

-- Wrong Role Action
Error: Penebak tries to send answer, or Instruktur tries to send question
Handling: Server validates role, ignores request
Recovery: No state change
```

### Error Logging Strategy

```lua
-- Error Severity Levels
CRITICAL: System cannot function, requires immediate attention
  - Missing Config_Module
  - Cannot create RemoteEvents
  - Multiple station initialization failures

WARNING: Degraded functionality, system continues
  - Single station disabled due to missing components
  - Word selection fallback used
  - Invalid remote event arguments

INFO: Normal operational events
  - Player disconnect during round
  - Rate limit enforcement
  - Round lifecycle events
```

### Graceful Degradation

The system is designed to degrade gracefully:

1. **Station-Level Isolation**: If one station fails, others continue operating
2. **Fallback Values**: Default values used when configuration or selection fails
3. **Automatic Cleanup**: Stuck states automatically resolve via timeouts
4. **State Validation**: System validates state before critical operations
5. **Connection Management**: All event connections tracked and cleaned up

### Security Considerations

**Server Authority**
- All game state managed server-side
- Client cannot directly modify Session_State
- Server validates all client requests

**Input Validation**
- Length limits enforced (200 char max for questions)
- Empty input rejected
- Type checking on all remote event arguments

**Rate Limiting**
- Maximum 1 action per second per player
- Prevents spam and abuse
- Enforced server-side

**Participant Verification**
- Every remote call validates player is active participant
- Non-participants cannot affect game state
- Role-based action validation

**Data Exposure**
- Target_Word only sent to Instruktur
- Penebak cannot access target word through any client-side means
- Server-side comparison for guess validation

**Exploit Prevention**
- No client-side game logic that affects outcomes
- Timer managed server-side only
- Win/Lose conditions determined server-side
- Protected calls prevent script injection

## Testing Strategy

### Dual Testing Approach

The Tebak Yuk system requires both unit testing and property-based testing for comprehensive coverage:

**Unit Tests**: Verify specific examples, edge cases, and integration points
**Property Tests**: Verify universal properties across all possible inputs

Both testing approaches are complementary and necessary. Unit tests catch concrete bugs in specific scenarios, while property tests verify general correctness across a wide range of inputs.

### Property-Based Testing Configuration

**Framework Selection**: For Roblox Lua, we will use **TestEZ** with custom property-based testing utilities, or implement a lightweight property testing framework using randomization.

**Test Configuration**:
- Minimum 100 iterations per property test (due to randomization)
- Each property test references its design document property
- Tag format: `-- Feature: tebak-yuk-minigame, Property {number}: {property_text}`

**Example Property Test Structure**:

```lua
-- Feature: tebak-yuk-minigame, Property 27: Case-Insensitive Guess Comparison
it("should compare guesses case-insensitively", function()
    for i = 1, 100 do
        local targetWord = generateRandomWord()
        local guess = randomizeCase(targetWord)
        local result = Station_Controller:_ValidateGuess(guess, targetWord)
        expect(result).to.equal(true)
    end
end)
```

### Unit Testing Strategy

**Component-Level Tests**:

1. **Config_Module Tests**
   - Verify Word_Database structure (Property 13)
   - Verify minimum 5 categories exist
   - Verify minimum 20 words per category (Property 13)
   - Verify all configuration values present
   - Verify default values correct

2. **Game_Manager Tests**
   - Verify remote events created at startup (Property 56)
   - Verify exactly 5 remote events exist
   - Verify station detection (Property 1)
   - Verify PlayerRemoving event handling (Property 50)

3. **Station_Controller Tests**
   - Verify seat occupancy detection (Property 2)
   - Verify role assignment (Properties 8, 9)
   - Verify round start timing (Property 3)
   - Verify timer initialization (Property 33)
   - Verify guess validation (Properties 27, 28, 29)
   - Verify win/lose conditions (Properties 28, 35, 46, 47)
   - Verify cleanup operations (Properties 43, 44, 45)
   - Verify disconnect handling (Properties 46, 47, 48, 49)
   - Verify rate limiting (Property 60)
   - Verify participant verification (Properties 58, 59)

4. **UI_Manager Tests**
   - Verify panel visibility based on role (Property 12)
   - Verify control enable/disable (Properties 52, 53)
   - Verify input validation (Properties 64, 65)
   - Verify textbox clearing (Property 54)

**Integration Tests**:

1. **Full Round Lifecycle**
   - Two players sit → roles assigned → word selected → questions/answers → correct guess → win condition → cleanup
   - Two players sit → roles assigned → word selected → timer expires → lose condition → cleanup
   - Two players sit → roles assigned → one player disconnects → lose condition → cleanup

2. **Multi-Station Concurrency**
   - Multiple stations running simultaneously
   - Verify station independence (Property 6)
   - Verify no cross-station interference

3. **Remote Event Flow**
   - Client sends question → server receives → broadcasts → clients update
   - Client sends answer → server receives → plays sound → broadcasts → clients update
   - Server sends StartRound → clients show appropriate UI
   - Server sends EndRound → clients disable controls

**Edge Case Tests**:

1. **Boundary Conditions**
   - Question exactly 200 characters
   - Question 201 characters (should truncate)
   - Empty question (should reject)
   - Timer at 0 seconds
   - Last second guess

2. **Error Conditions**
   - Missing station components (Property 63)
   - Invalid remote event arguments (Property 67)
   - Non-participant remote calls (Property 59)
   - Rate limit violations (Property 60)
   - Word selection failure (Property 66)

3. **Race Conditions**
   - Both players disconnect simultaneously
   - Guess submitted at exact timeout moment
   - Multiple rapid questions/answers
   - Player disconnects during cleanup

### Property-Based Testing Strategy

**Generator Functions**:

```lua
-- Random word generator
function generateRandomWord(): string
    local categories = {"Hewan", "Makanan", "Benda", "Profesi", "Tempat"}
    local category = categories[math.random(#categories)]
    local words = Config.Word_Database[category]
    return words[math.random(#words)]
end

-- Random case variation
function randomizeCase(word: string): string
    local result = ""
    for i = 1, #word do
        local char = word:sub(i, i)
        if math.random() > 0.5 then
            result = result .. char:upper()
        else
            result = result .. char:lower()
        end
    end
    return result
end

-- Random player generator
function generateRandomPlayer(): Player
    -- Create mock player with random properties
end

-- Random question generator
function generateRandomQuestion(): string
    local length = math.random(1, 200)
    -- Generate random string of specified length
end

-- Random answer type generator
function generateRandomAnswerType(): string
    local types = {"Ya", "Tidak", "Bisa Jadi"}
    return types[math.random(#types)]
end
```

**Property Test Examples**:

```lua
-- Feature: tebak-yuk-minigame, Property 15: Target Word from Selected Category
describe("Word Selection Properties", function()
    it("should always select target word from chosen category", function()
        for i = 1, 100 do
            local category = selectRandomCategory()
            local targetWord = selectWordFromCategory(category)
            local wordsInCategory = Config.Word_Database[category]
            expect(table.find(wordsInCategory, targetWord)).to.be.ok()
        end
    end)
end)

-- Feature: tebak-yuk-minigame, Property 17: Letter Count Accuracy
describe("Letter Count Properties", function()
    it("should display accurate letter count for any word", function()
        for i = 1, 100 do
            local word = generateRandomWord()
            local displayedCount = getLetterCountDisplay(word)
            expect(displayedCount).to.equal(#word)
        end
    end)
end)

-- Feature: tebak-yuk-minigame, Property 6: Station Independence
describe("Station Independence Properties", function()
    it("should not affect other stations when one station changes state", function()
        for i = 1, 100 do
            local station1 = createMockStation()
            local station2 = createMockStation()
            local initialState2 = captureState(station2)
            
            -- Perform random action on station1
            performRandomAction(station1)
            
            local finalState2 = captureState(station2)
            expect(finalState2).to.equal(initialState2)
        end
    end)
end)

-- Feature: tebak-yuk-minigame, Property 65: Question Length Truncation
describe("Input Validation Properties", function()
    it("should truncate any question over 200 characters to exactly 200", function()
        for i = 1, 100 do
            local length = math.random(201, 1000)
            local longQuestion = generateRandomString(length)
            local truncated = UI_Manager:_ValidateInput(longQuestion)
            expect(#truncated).to.equal(200)
        end
    end)
end)
```

### Test Coverage Goals

**Code Coverage**:
- Minimum 80% line coverage for all modules
- 100% coverage for critical paths (win/lose conditions, cleanup, validation)
- 100% coverage for error handling paths

**Property Coverage**:
- All 71 correctness properties implemented as property-based tests
- Minimum 100 iterations per property test
- Edge cases covered by unit tests

**Integration Coverage**:
- All remote event flows tested end-to-end
- All round lifecycle paths tested (win, lose, disconnect)
- Multi-station scenarios tested

### Testing Tools and Environment

**Framework**: TestEZ (Roblox testing framework)
**Mocking**: Custom mock objects for Player, Seat, RemoteEvent
**Assertions**: TestEZ expect() assertions
**Test Runner**: Roblox Studio test runner or CI/CD integration
**Coverage**: Manual coverage tracking via test documentation

### Continuous Testing

**Pre-Commit Tests**:
- Run all unit tests
- Run fast property tests (10 iterations)

**CI/CD Pipeline Tests**:
- Run all unit tests
- Run full property tests (100 iterations)
- Run integration tests
- Generate coverage report

**Manual Testing**:
- Full gameplay sessions with 2+ players
- Multi-station stress testing
- Network condition testing (lag, disconnect)
- Edge case scenario testing

### Test Maintenance

- Update tests when requirements change
- Add new property tests for new features
- Refactor tests to match code refactoring
- Review test failures and update generators if needed
- Document any property test failures with counterexamples

