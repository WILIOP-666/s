# Implementation Plan: Tebak Yuk Minigame System

## Overview

This implementation plan breaks down the Tebak Yuk minigame system into discrete, actionable coding tasks. The system is a modular, multiplayer word-guessing game for Roblox with clean client-server architecture, minimal remote events, and comprehensive error handling.

The implementation follows a bottom-up approach: configuration → core components → remote events → UI → integration → testing.

## Tasks

- [x] 1. Create project structure and configuration module
  - Create ReplicatedStorage/TebakYukSystem model structure
  - Create Config_Module with Word_Database (5 categories, 20+ words each)
  - Define timing parameters (RoundDuration: 180s, WaitTimeBeforeStart: 3s, ResultDisplayDuration: 5s)
  - Define sound and visual settings
  - Add UI text templates
  - _Requirements: 3.1, 3.2, 3.3, 6.1, 10.1, 10.2, 10.3, 10.4, 10.5, 10.6, 12.1, 12.2, 12.6_

- [x] 1.1 Write property tests for Config_Module
  - **Property 13: Minimum Words Per Category** - Validates: Requirements 3.3
  - Test that each category has at least 20 words
  - _Requirements: 3.3_

- [x] 2. Create Station model template
  - Create Station model with SeatA and SeatB (Seat instances)
  - Add StatusBoard, PenebakBoard, PenjawabBoard, KategoriBoard (Parts with SurfaceGui)
  - Add Sounds folder with SoundYes, SoundNo, SoundMaybe, SoundWin, SoundLose
  - Add Effects folder with WinParticles (ParticleEmitter)
  - Configure all SurfaceGui TextLabels with proper formatting
  - _Requirements: 12.7_

- [x] 3. Implement Game_Manager server script
  - [x] 3.1 Create Game_Manager script in TebakYukSystem
    - Implement Initialize() method
    - Implement _CreateRemoteEvents() to create 5 remote events in ReplicatedStorage/GameRemotes
    - Implement _DetectStations() to find all Station models in Workspace/AllStations
    - Implement _ValidateConfig() to verify Config_Module has required data
    - Implement GetRemoteEvent(eventName) method
    - _Requirements: 1.1, 11.1, 11.2, 12.2_
  
  - [x] 3.2 Write property tests for Game_Manager
    - **Property 1: Station Detection Completeness** - Validates: Requirements 1.1
    - **Property 56: Remote Event Creation at Server Start** - Validates: Requirements 11.2
    - _Requirements: 1.1, 11.2_
  
  - [x] 3.3 Implement global player disconnect handling
    - Implement OnPlayerRemoving(player) method
    - Connect to Players.PlayerRemoving event
    - Notify all Station_Controllers when player disconnects
    - _Requirements: 8.6_
  
  - [x] 3.4 Write property test for player disconnect notification
    - **Property 50: Global Disconnect Notification** - Validates: Requirements 8.6
    - _Requirements: 8.6_

- [x] 4. Checkpoint - Verify configuration and initialization
  - Ensure all tests pass, ask the user if questions arise.

- [~] 5. Implement Station_Controller server script
  - [x] 5.1 Create Station_Controller constructor and state management
    - Implement Station_Controller.new(stationModel) constructor
    - Define Session_State type structure
    - Implement Start() method to begin monitoring seats
    - Implement _OnSeatOccupied(seat, player) for seat detection
    - _Requirements: 1.2, 7.1, 7.2_
  
  - [x] 5.2 Write property tests for seat occupancy
    - **Property 2: Player Registration on Seat Occupancy** - Validates: Requirements 1.2
    - **Property 39: Session State Creation on Round Start** - Validates: Requirements 7.1
    - _Requirements: 1.2, 7.1_
  
  - [x] 5.3 Implement role assignment and round start logic
    - Implement _StartRound() method
    - Assign SeatA player as Penebak, SeatB player as Instruktur
    - Select random category and target word from Config_Module
    - Calculate letter count
    - Wait WaitTimeBeforeStart duration before starting
    - Fire StartRound remote event with role-specific data
    - _Requirements: 1.3, 2.1, 2.2, 3.4, 3.5, 3.7_
  
  - [x] 5.4 Write property tests for role assignment and word selection
    - **Property 3: Round Start Timing After Seat Fill** - Validates: Requirements 1.3
    - **Property 8: SeatA Player Assigned as Penebak** - Validates: Requirements 2.1
    - **Property 9: SeatB Player Assigned as Instruktur** - Validates: Requirements 2.2
    - **Property 14: Category Selection from Database** - Validates: Requirements 3.4
    - **Property 15: Target Word from Selected Category** - Validates: Requirements 3.5
    - **Property 17: Letter Count Accuracy** - Validates: Requirements 3.7
    - _Requirements: 1.3, 2.1, 2.2, 3.4, 3.5, 3.7_
  
  - [~] 5.5 Implement seat locking during active rounds
    - Implement seat locking mechanism to prevent non-participants from sitting
    - Unlock seats after round ends
    - _Requirements: 1.4_
  
  - [~] 5.6 Write property test for seat locking
    - **Property 4: Seat Locking During Active Round** - Validates: Requirements 1.4
    - _Requirements: 1.4_
  
  - [~] 5.7 Implement timer system
    - Implement _UpdateTimer() method with countdown logic
    - Update StatusBoard with MM:SS formatted time
    - Check for timeout condition
    - Store timer thread in Session_State
    - _Requirements: 6.2, 6.3, 6.5_
  
  - [~] 5.8 Write property tests for timer system
    - **Property 33: Timer Initialization on Round Start** - Validates: Requirements 6.2
    - **Property 34: Timer Display Updates** - Validates: Requirements 6.3
    - **Property 36: Time Format MM:SS** - Validates: Requirements 6.5
    - _Requirements: 6.2, 6.3, 6.5_

- [~] 6. Implement question and answer handling in Station_Controller
  - [~] 6.1 Implement question handling
    - Implement _OnQuestionReceived(player, question) method
    - Validate player is Penebak using _ValidateRemoteCall()
    - Display question on StatusBoard
    - Store question in Session_State
    - Broadcast question via UpdateUI event
    - _Requirements: 4.2, 4.3_
  
  - [~] 6.2 Write property tests for question handling
    - **Property 20: Question Transmission via Remote Event** - Validates: Requirements 4.2
    - **Property 21: Question Display on StatusBoard** - Validates: Requirements 4.3
    - _Requirements: 4.2, 4.3_
  
  - [~] 6.3 Implement answer handling
    - Implement _OnAnswerReceived(player, answerType) method
    - Validate player is Instruktur using _ValidateRemoteCall()
    - Play corresponding sound effect (SoundYes, SoundNo, SoundMaybe)
    - Display answer on StatusBoard
    - Store answer in Session_State
    - Broadcast answer via UpdateUI event
    - _Requirements: 4.5, 4.6, 4.7, 4.8_
  
  - [~] 6.4 Write property tests for answer handling
    - **Property 23: Answer Transmission via Remote Event** - Validates: Requirements 4.5
    - **Property 24: Answer Display on StatusBoard** - Validates: Requirements 4.6
    - **Property 25: Sound Effect Matches Answer Type** - Validates: Requirements 4.7
    - **Property 26: Answer Broadcast to Penebak** - Validates: Requirements 4.8
    - _Requirements: 4.5, 4.6, 4.7, 4.8_

- [~] 7. Implement guess validation and win/lose conditions
  - [~] 7.1 Implement guess validation
    - Implement _ValidateGuess(guess) method with case-insensitive comparison
    - Handle correct guess: trigger Win_Condition
    - Handle incorrect guess: display "Salah, coba lagi" feedback
    - Allow multiple guess attempts
    - _Requirements: 5.1, 5.2, 5.3, 5.4_
  
  - [~] 7.2 Write property tests for guess validation
    - **Property 27: Case-Insensitive Guess Comparison** - Validates: Requirements 5.1
    - **Property 28: Win Condition on Correct Guess** - Validates: Requirements 5.2
    - **Property 29: Incorrect Guess Feedback** - Validates: Requirements 5.3
    - **Property 30: Multiple Guess Attempts Allowed** - Validates: Requirements 5.4
    - _Requirements: 5.1, 5.2, 5.3, 5.4_
  
  - [~] 7.3 Implement Win_Condition
    - Implement _OnWinCondition() method
    - Display Target_Word on StatusBoard with win message
    - Play SoundWin
    - Activate ParticleEmitter for configured duration
    - Fire EndRound event with "Win" result
    - _Requirements: 5.5, 5.6_
  
  - [~] 7.4 Write property tests for Win_Condition
    - **Property 31: Target Word Reveal on Win** - Validates: Requirements 5.5
    - **Property 32: Win Feedback Audio and Visual** - Validates: Requirements 5.6
    - _Requirements: 5.5, 5.6_
  
  - [~] 7.5 Implement Lose_Condition
    - Implement _OnLoseCondition(reason) method
    - Handle timeout: display "Waktu Habis!" with Target_Word
    - Handle disconnect: display "Pemain keluar"
    - Play SoundLose
    - Fire EndRound event with "Lose" result
    - _Requirements: 6.4, 6.6, 6.7, 8.4_
  
  - [~] 7.6 Write property tests for Lose_Condition
    - **Property 35: Lose Condition on Timer Expiration** - Validates: Requirements 6.4
    - **Property 37: Timeout Message Display** - Validates: Requirements 6.6
    - **Property 38: Lose Feedback Audio** - Validates: Requirements 6.7
    - **Property 49: Disconnect Message Display** - Validates: Requirements 8.4
    - _Requirements: 6.4, 6.6, 6.7, 8.4_

- [~] 8. Checkpoint - Verify core game logic
  - Ensure all tests pass, ask the user if questions arise.

- [~] 9. Implement cleanup and state management
  - [~] 9.1 Implement round end and cleanup
    - Implement _EndRound() method
    - Wait ResultDisplayDuration before cleanup
    - Implement _Cleanup() method
    - Clear Session_State including player references
    - Disconnect all event connections
    - Reset all UI boards to default state
    - Unlock seats
    - Set station status to "Menunggu Pemain"
    - _Requirements: 7.3, 7.4, 7.5, 7.6, 7.7, 7.8, 7.9_
  
  - [~] 9.2 Write property tests for cleanup
    - **Property 7: State Reset After Round End** - Validates: Requirements 1.7, 7.9
    - **Property 41: EndRound Event on Win or Lose** - Validates: Requirements 7.3
    - **Property 42: Result Display Delay** - Validates: Requirements 7.4
    - **Property 43: Session State Cleanup After Delay** - Validates: Requirements 7.5
    - **Property 44: UI Board Reset on Cleanup** - Validates: Requirements 7.6
    - **Property 45: Event Connection Cleanup** - Validates: Requirements 7.7
    - _Requirements: 1.7, 7.3, 7.4, 7.5, 7.6, 7.7, 7.9_
  
  - [~] 9.3 Implement player disconnect handling
    - Implement OnPlayerDisconnect(player) method
    - Immediately trigger Lose_Condition when either player disconnects
    - Complete cleanup within 1 second
    - _Requirements: 1.5, 8.1, 8.2, 8.3, 8.5_
  
  - [~] 9.4 Write property tests for disconnect handling
    - **Property 5: Round Termination on Player Departure** - Validates: Requirements 1.5
    - **Property 46: Lose Condition on Penebak Disconnect** - Validates: Requirements 8.1
    - **Property 47: Lose Condition on Instruktur Disconnect** - Validates: Requirements 8.2
    - **Property 48: Rapid Cleanup on Disconnect** - Validates: Requirements 8.3
    - _Requirements: 1.5, 8.1, 8.2, 8.3_

- [~] 10. Implement security and validation
  - [~] 10.1 Implement remote call validation
    - Implement _ValidateRemoteCall(player, requiredRole) method
    - Verify player is active participant in station
    - Verify player has correct role for action
    - Reject non-participant requests
    - _Requirements: 11.3, 11.4, 11.5_
  
  - [~] 10.2 Write property tests for validation
    - **Property 57: Remote Call Validation** - Validates: Requirements 11.3
    - **Property 58: Active Participant Verification** - Validates: Requirements 11.4
    - **Property 59: Non-Participant Request Rejection** - Validates: Requirements 11.5
    - _Requirements: 11.3, 11.4, 11.5_
  
  - [~] 10.3 Implement rate limiting
    - Implement _RateLimitCheck(player, action) method
    - Enforce max 1 action per second per player
    - Track last action timestamp in Session_State
    - _Requirements: 11.6_
  
  - [~] 10.4 Write property test for rate limiting
    - **Property 60: Rate Limiting on Actions** - Validates: Requirements 11.6
    - _Requirements: 11.6_

- [~] 11. Implement UI_Manager client script
  - [~] 11.1 Create UI_Manager LocalScript
    - Create UI_Manager in StarterPlayer.StarterPlayerScripts
    - Implement Initialize() method
    - Setup references to PlayerGui elements (PanelA, PanelB)
    - Connect to remote events from ReplicatedStorage/GameRemotes
    - _Requirements: 12.2_
  
  - [~] 11.2 Implement role-based UI display
    - Implement _OnStartRound(role, category, letterCount, targetWord) handler
    - Implement _ShowPanelA() for Penebak (question input, guess input)
    - Implement _ShowPanelB(targetWord) for Instruktur (answer buttons, target word display)
    - Implement _HideAllPanels() for non-participants
    - Display category and letter count
    - Only show target word to Instruktur
    - _Requirements: 2.5, 2.6, 2.7, 3.8, 9.1, 9.2, 9.3_
  
  - [~] 11.3 Write property tests for UI visibility
    - **Property 12: Role-Based UI Panel Visibility** - Validates: Requirements 2.5, 2.6, 2.7
    - **Property 18: Target Word Visibility Restriction** - Validates: Requirements 3.8
    - **Property 51: UI Hidden When Not in Station** - Validates: Requirements 9.1
    - _Requirements: 2.5, 2.6, 2.7, 3.8, 9.1_
  
  - [~] 11.4 Implement input handling and validation
    - Implement _OnSendQuestionClicked() handler
    - Implement _ValidateInput(text) method (empty check, 200 char limit)
    - Send AskQuestion event to server
    - Clear textbox after sending
    - Implement _OnAnswerButtonClicked(answerType) handler
    - Send SendAnswer event to server
    - _Requirements: 4.1, 4.2, 4.4, 4.5, 9.7, 14.3, 14.4_
  
  - [~] 11.5 Write property tests for input validation
    - **Property 64: Empty Question Rejection** - Validates: Requirements 14.3
    - **Property 65: Question Length Truncation** - Validates: Requirements 14.4
    - **Property 54: TextBox Cleared After Question Sent** - Validates: Requirements 9.7
    - _Requirements: 9.7, 14.3, 14.4_
  
  - [~] 11.6 Implement UI state management
    - Implement _EnableControls(role) method
    - Implement _DisableControls() method
    - Implement _OnEndRound(result, targetWord) handler
    - Implement _OnUpdateUI(updateType, data) handler
    - _Requirements: 9.4, 9.5, 9.6_
  
  - [~] 11.7 Write property tests for UI state
    - **Property 19: Penebak Input Enabled During Active Round** - Validates: Requirements 4.1
    - **Property 22: Instruktur Answer Buttons Enabled During Active Round** - Validates: Requirements 4.4
    - **Property 52: Controls Disabled When Round Inactive** - Validates: Requirements 9.4, 9.6
    - **Property 53: Controls Enabled Based on Role During Active Round** - Validates: Requirements 9.5
    - _Requirements: 4.1, 4.4, 9.4, 9.5, 9.6_

- [~] 12. Implement UI boards display system
  - [~] 12.1 Implement StatusBoard updates in Station_Controller
    - Implement _UpdateStatusBoard(text) method
    - Display "Menunggu Pemain" when idle
    - Display countdown "Memulai dalam 3..." when seats filled
    - Display remaining time during active round
    - Display questions and answers
    - Display win/lose messages with target word
    - Format text as readable and centered
    - _Requirements: 15.1, 15.2, 15.3, 15.4, 15.5, 15.6, 15.7, 15.8_
  
  - [~] 12.2 Write property tests for StatusBoard display
    - **Property 69: Idle Status Display** - Validates: Requirements 15.1
    - **Property 70: Countdown Status Display** - Validates: Requirements 15.2
    - **Property 71: StatusBoard Text Formatting** - Validates: Requirements 15.8
    - _Requirements: 15.1, 15.2, 15.8_
  
  - [~] 12.3 Implement player name boards
    - Update PenebakBoard with Penebak name on round start
    - Update PenjawabBoard with Instruktur name on round start
    - Update KategoriBoard with selected category
    - Clear all boards on cleanup
    - _Requirements: 2.3, 2.4, 3.6_
  
  - [~] 12.4 Write property tests for name boards
    - **Property 10: Penebak Name Display** - Validates: Requirements 2.3
    - **Property 11: Instruktur Name Display** - Validates: Requirements 2.4
    - **Property 16: Category Display on Board** - Validates: Requirements 3.6
    - _Requirements: 2.3, 2.4, 3.6_

- [~] 13. Checkpoint - Verify UI and display systems
  - Ensure all tests pass, ask the user if questions arise.

- [~] 14. Implement error handling and resilience
  - [~] 14.1 Add error handling to Station_Controller
    - Wrap all game logic in pcall for runtime error protection
    - Implement station validation on initialization
    - Check for required child objects (seats, boards, sounds)
    - Log errors and disable station if validation fails
    - Implement fallback word "ERROR" for word selection failures
    - _Requirements: 14.1, 14.2, 14.5, 14.7_
  
  - [~] 14.2 Write property tests for error handling
    - **Property 63: Station Disabled on Missing Required Objects** - Validates: Requirements 14.1
    - **Property 66: Fallback Word on Selection Failure** - Validates: Requirements 14.5
    - **Property 68: Error Resilience via Protected Calls** - Validates: Requirements 14.7
    - _Requirements: 14.1, 14.5, 14.7_
  
  - [~] 14.3 Add invalid argument handling
    - Validate all remote event arguments
    - Log warnings for invalid arguments
    - Ignore invalid requests without crashing
    - _Requirements: 14.6_
  
  - [~] 14.4 Write property test for invalid arguments
    - **Property 67: Invalid Argument Rejection** - Validates: Requirements 14.6
    - _Requirements: 14.6_

- [~] 15. Implement sound and visual effects
  - [~] 15.1 Configure sound system
    - Set sound volume from Config_Module for all sounds
    - Ensure sounds play at correct moments (answer types, win, lose)
    - _Requirements: 13.1, 13.2, 13.3, 13.4, 13.5, 13.7_
  
  - [~] 15.2 Write property test for sound configuration
    - **Property 62: Sound Volume from Configuration** - Validates: Requirements 13.7
    - _Requirements: 13.7_
  
  - [~] 15.3 Configure particle effects
    - Activate WinParticles on Win_Condition
    - Set particle duration from Config_Module
    - _Requirements: 13.6_

- [~] 16. Implement station independence and multi-station support
  - [~] 16.1 Verify station isolation
    - Ensure each Station_Controller operates independently
    - Verify Session_State is per-station
    - Test that actions on one station don't affect others
    - _Requirements: 1.6_
  
  - [~] 16.2 Write property test for station independence
    - **Property 6: Station Independence** - Validates: Requirements 1.6
    - _Requirements: 1.6_

- [~] 17. Wire all components together
  - [~] 17.1 Create main initialization script
    - Create server script in ServerScriptService to initialize Game_Manager
    - Call Game_Manager:Initialize() on server start
    - Ensure all stations are detected and initialized
    - Verify all remote events are created
    - _Requirements: 1.1, 11.2_
  
  - [~] 17.2 Connect Station_Controller to remote events
    - Connect AskQuestion event to _OnQuestionReceived
    - Connect SendAnswer event to _OnAnswerReceived
    - Store all connections in Session_State for cleanup
    - _Requirements: 4.2, 4.5, 7.7_
  
  - [~] 17.3 Verify script references
    - Ensure Station models reference scripts via require() from ReplicatedStorage
    - Verify no external dependencies outside TebakYukSystem
    - _Requirements: 12.3, 12.4_
  
  - [~] 17.4 Write property test for script references
    - **Property 61: Station Script References via Require** - Validates: Requirements 12.3
    - _Requirements: 12.3_

- [~] 18. Implement configuration flexibility
  - [~] 18.1 Verify configuration system
    - Test that changing Config_Module values affects behavior
    - Verify no hardcoded values in game logic
    - Ensure all timing, sound, and text values come from Config_Module
    - _Requirements: 10.7_
  
  - [~] 18.2 Write property test for configuration changes
    - **Property 55: Configuration Changes Affect Behavior** - Validates: Requirements 10.7
    - _Requirements: 10.7_

- [~] 19. Final checkpoint - Integration testing
  - Ensure all tests pass, ask the user if questions arise.

- [~] 20. Write integration tests
  - [~] 20.1 Test full round lifecycle (win scenario)
    - Two players sit → roles assigned → word selected → questions/answers → correct guess → win condition → cleanup
    - _Requirements: All_
  
  - [~] 20.2 Test full round lifecycle (timeout scenario)
    - Two players sit → roles assigned → word selected → timer expires → lose condition → cleanup
    - _Requirements: All_
  
  - [~] 20.3 Test full round lifecycle (disconnect scenario)
    - Two players sit → roles assigned → one player disconnects → lose condition → cleanup
    - _Requirements: All_
  
  - [~] 20.4 Test multi-station concurrency
    - Multiple stations running simultaneously
    - Verify station independence
    - Verify no cross-station interference
    - _Requirements: 1.6_
  
  - [~] 20.5 Test remote event flows
    - Client sends question → server receives → broadcasts → clients update
    - Client sends answer → server receives → plays sound → broadcasts → clients update
    - Server sends StartRound → clients show appropriate UI
    - Server sends EndRound → clients disable controls
    - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5, 11.6_

- [~] 21. Write edge case tests
  - [~] 21.1 Test boundary conditions
    - Question exactly 200 characters
    - Question 201 characters (should truncate)
    - Empty question (should reject)
    - Timer at 0 seconds
    - Last second guess
    - _Requirements: 14.3, 14.4_
  
  - [~] 21.2 Test error conditions
    - Missing station components
    - Invalid remote event arguments
    - Non-participant remote calls
    - Rate limit violations
    - Word selection failure
    - _Requirements: 14.1, 14.2, 14.5, 14.6_
  
  - [~] 21.3 Test race conditions
    - Both players disconnect simultaneously
    - Guess submitted at exact timeout moment
    - Multiple rapid questions/answers
    - Player disconnects during cleanup
    - _Requirements: 8.1, 8.2, 8.3_

## Notes

- Tasks marked with `*` are optional and can be skipped for faster MVP
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation at key milestones
- Property tests validate universal correctness properties from the design document
- Unit tests validate specific examples and edge cases
- All property test tasks explicitly reference their property number from the design document
- The implementation uses Lua for Roblox platform
- Testing framework: TestEZ with custom property-based testing utilities
- Minimum 100 iterations per property test recommended
