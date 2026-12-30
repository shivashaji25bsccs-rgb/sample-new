# PawCover Data Management Review

All PawCover modules store data locally on the device as JSON using consistent `toJson()` / `fromJson()` models:

| Module | Model | Storage Service | File |
| --- | --- | --- | --- |
| Pets | `PetModel` | `PetStorageService` | `pawcover_pets.json` |
| Saved Plans & Insurance | `SavedPolicyModel` | `SavedPlanStorageService` | `pawcover_saved_plans.json` |
| Health Documents | `HealthDocumentModel` | `DocumentStorageService` | `pawcover_documents.json` |
| Claims | `ClaimModel` | `ClaimStorageService` | `pawcover_claims.json` |
| Reminders | `ReminderModel` | `ReminderStorageService` | `pawcover_reminders.json` |
| User Profile & Settings | `UserProfileModel` | `UserSettingsService` | `pawcover_user_settings.json` |

## Safety & Recovery
- Added `lib/utils/local_json_store.dart` (`LocalJsonStore`) providing:
  - **Atomic-style writes** (`.tmp` write + flush + rename) to prevent partial writes and accidental data loss.
  - **Corruption recovery** (backs up unreadable files to `.corrupt` and returns a safe fallback instead of crashing).
- All storage services already guard against missing files and decode errors and provide empty states in the UI.

## Verification Note
- `flutter` is not currently available in `PATH` in this environment, so runtime restart tests (`flutter test` / emulator run) could not be executed here.
