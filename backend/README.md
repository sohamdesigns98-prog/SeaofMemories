# SeaMemories Backend

**Current app status:** Backend services are **stubbed** — no Firebase SDK in the iOS target. The app runs fully local (session state + procedural sea).

Scaffold kept for a future Firebase integration:

| Path | Purpose |
|------|---------|
| `SeaMemories/Services/` | `AuthService`, `BottleRepository`, `SaveRepository`, `BackendCoordinator` |
| `SeaMemories/Models/BottleDocument.swift` | Firestore document shapes |
| `backend/firestore.rules` | Security rules (deploy when enabling Firestore) |

## Re-enabling Firebase later

1. Add Firebase iOS SDK (Auth + Firestore) via SPM.
2. Restore `FirebaseApp.configure()` at launch.
3. Replace stub bodies in `Services/*.swift` with Firestore/Auth calls.
4. Enable Anonymous Auth + Firestore in Firebase Console; deploy `firestore.rules`.
5. Align Xcode bundle ID with `GoogleService-Info.plist` (or download a new plist).

See git history for the previous Firebase implementation of the repositories.
