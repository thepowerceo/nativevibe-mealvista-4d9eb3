# Data Contract

## Backend: nvdata

## Collections

### user_profiles
- **Description**: Stores each CalorieCam user's editable profile, nutrition preferences, and daily goals.
- **User-scoped**: yes
- **Consumed by**: ProfileScreen, HomeScreen
- **Operations**: create, read, update
- **Fields**:

  | Field | Type | Required | Default | Description |
  |-------|------|----------|---------|-------------|
  | id | string | yes | auth user id | Document identifier. Must match the authenticated user's id when possible for direct lookup. |
  | owner_uid | string | yes | auth user id | NativeVibe owner field used for user-scoped access. |
  | email | string | no | - | User email from managed auth when available. |
  | display_name | string | no | "CalorieCam User" | Friendly profile name shown in the Profile tab. |
  | avatar_url | string | no | - | Optional public profile image URL stored in NV storage. |
  | daily_calorie_goal | number | yes | 2000 | User's target calories per day. |
  | protein_goal_g | number | no | 120 | Daily protein goal in grams. |
  | carb_goal_g | number | no | 220 | Daily carbohydrate goal in grams. |
  | fat_goal_g | number | no | 65 | Daily fat goal in grams. |
  | preferred_units | string | yes | "metric" | Preferred measurement system. Allowed values: `metric`, `imperial`. |
  | activity_level | string | no | "moderate" | Self-reported activity level. Allowed values: `low`, `moderate`, `high`. |
  | onboarding_completed | boolean | yes | false | Whether profile setup has been completed. |
  | created_at | string (ISO 8601) | yes | server time | Creation timestamp. |
  | updated_at | string (ISO 8601) | yes | server time | Last profile update timestamp. |

### meal_logs
- **Description**: Stores every photographed meal, AI identification result, estimated calories, and final logged nutrition entry.
- **User-scoped**: yes
- **Consumed by**: HomeScreen, HistoryScreen, ProfileScreen
- **Operations**: create, read, update, delete
- **Fields**:

  | Field | Type | Required | Default | Description |
  |-------|------|----------|---------|-------------|
  | id | string | yes | generated doc id | Unique meal log identifier. |
  | owner_uid | string | yes | auth user id | NativeVibe owner field used for user-scoped access. |
  | profile_id | string | yes | auth user id | Reference to `user_profiles.id` for the logging user. |
  | meal_name | string | yes | - | Primary meal title shown in cards and history lists, such as "Chicken Burrito Bowl". |
  | meal_type | string | yes | "meal" | Category of eating occasion. Allowed values: `breakfast`, `lunch`, `dinner`, `snack`, `meal`. |
  | photo_url | string | yes | - | Public image URL for the uploaded meal photo. |
  | photo_storage_path | string | yes | - | NV storage path used for cleanup or re-fetching the uploaded image. |
  | captured_at | string (ISO 8601) | yes | server time | Timestamp when the meal photo was captured or logged. |
  | logged_date | string (YYYY-MM-DD) | yes | current local day | Calendar day bucket used by Home and History summaries. |
  | estimated_calories | number | yes | 0 | Final calorie estimate accepted by the user. |
  | estimated_protein_g | number | no | 0 | Estimated protein grams. |
  | estimated_carbs_g | number | no | 0 | Estimated carbohydrate grams. |
  | estimated_fat_g | number | no | 0 | Estimated fat grams. |
  | estimated_fiber_g | number | no | 0 | Estimated fiber grams when available. |
  | serving_size_text | string | no | - | Human-readable serving description such as "1 bowl" or "2 slices". |
  | ai_summary | string | no | - | Short natural-language explanation from AI, e.g. identified foods and calorie rationale. |
  | ai_confidence | number | no | - | Confidence score from 0 to 1 for the AI estimate. |
  | ai_model_source | string | no | "nv_ai" | Identifier for the managed AI source used to generate the result. |
  | identified_items | array<object> | yes | [] | Structured list of detected food components and per-item estimates. |
  | user_notes | string | no | - | Optional user-entered notes, such as ingredients or context. |
  | is_favorite | boolean | yes | false | Whether the user starred this entry for quick reference. |
  | analysis_status | string | yes | "completed" | Processing state. Allowed values: `pending_upload`, `analyzing`, `completed`, `failed`, `edited`. |
  | last_error_message | string | no | - | Error detail when analysis fails, used for retry messaging. |
  | created_at | string (ISO 8601) | yes | server time | Record creation timestamp. |
  | updated_at | string (ISO 8601) | yes | server time | Last meal log update timestamp. |

#### meal_logs.identified_items object shape

  | Field | Type | Required | Default | Description |
  |-------|------|----------|---------|-------------|
  | name | string | yes | - | Detected food item name. |
  | estimated_calories | number | yes | 0 | Per-item calorie estimate. |
  | estimated_protein_g | number | no | 0 | Per-item protein estimate. |
  | estimated_carbs_g | number | no | 0 | Per-item carbohydrate estimate. |
  | estimated_fat_g | number | no | 0 | Per-item fat estimate. |
  | portion_text | string | no | - | Human-readable portion estimate. |
  | confidence | number | no | - | Per-item confidence score from 0 to 1. |

## Relationships
- `user_profiles.id` -> owned by the authenticated NativeVibe user.
- `meal_logs.profile_id` -> references `user_profiles.id`.
- `meal_logs.owner_uid` -> must match the current signed-in user's owner scope.
- One `user_profiles` record can have many `meal_logs` records.

## Screen Data Consumption
- **HomeScreen**
  - Reads `user_profiles` to show daily goal and remaining calories.
  - Creates `meal_logs` after photo upload and AI analysis.
  - Updates `meal_logs` if the user edits meal name, calories, or notes before final save.
- **HistoryScreen**
  - Lists `meal_logs` grouped by `logged_date`.
  - Reads full `meal_logs` records for detail views.
  - Updates `meal_logs` for favorites or manual corrections.
  - Deletes `meal_logs` when the user removes an entry.
- **ProfileScreen**
  - Reads and updates `user_profiles`.
  - May read aggregated `meal_logs` for lightweight stats such as entries count or average daily calories.

## CRUD Contract by Collection

### user_profiles
- **Create**: Create once after sign-in, anonymous sign-in, or onboarding if no profile exists.
- **Read**: Read current user's profile on app launch and Profile tab open.
- **Update**: Update goals, display name, units, avatar, and onboarding state.
- **Delete**: Not supported in-app for this phase.

### meal_logs
- **Create**: Create after successful image upload and AI meal analysis, or after user confirms manual edits.
- **Read**: Read for today's summary, history list, and entry details.
- **Update**: Update notes, favorite state, corrected calories/macros, and analysis status.
- **Delete**: Allow deletion by owner from History.

## Seed Data

### user_profiles
- `user_demo_1`
  - id: `user_demo_1`
  - owner_uid: `user_demo_1`
  - email: `alex@example.com`
  - display_name: `Alex Chen`
  - avatar_url: `https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400`
  - daily_calorie_goal: 2100
  - protein_goal_g: 135
  - carb_goal_g: 230
  - fat_goal_g: 70
  - preferred_units: `metric`
  - activity_level: `moderate`
  - onboarding_completed: true
  - created_at: `2026-07-09T08:00:00Z`
  - updated_at: `2026-07-09T08:00:00Z`

- `user_demo_2`
  - id: `user_demo_2`
  - owner_uid: `user_demo_2`
  - email: `maria@example.com`
  - display_name: `Maria Lopez`
  - avatar_url: `https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400`
  - daily_calorie_goal: 1800
  - protein_goal_g: 110
  - carb_goal_g: 190
  - fat_goal_g: 60
  - preferred_units: `imperial`
  - activity_level: `high`
  - onboarding_completed: true
  - created_at: `2026-07-08T10:30:00Z`
  - updated_at: `2026-07-08T10:30:00Z`

- `user_demo_3`
  - id: `user_demo_3`
  - owner_uid: `user_demo_3`
  - email: `sam@example.com`
  - display_name: `Sam Patel`
  - avatar_url: `https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=400`
  - daily_calorie_goal: 2400
  - protein_goal_g: 150
  - carb_goal_g: 260
  - fat_goal_g: 75
  - preferred_units: `metric`
  - activity_level: `low`
  - onboarding_completed: false
  - created_at: `2026-07-07T07:15:00Z`
  - updated_at: `2026-07-07T07:15:00Z`

### meal_logs
- `meal_demo_1`
  - id: `meal_demo_1`
  - owner_uid: `user_demo_1`
  - profile_id: `user_demo_1`
  - meal_name: `Chicken Burrito Bowl`
  - meal_type: `lunch`
  - photo_url: `https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800`
  - photo_storage_path: `meal_photos/user_demo_1/meal_demo_1.jpg`
  - captured_at: `2026-07-09T12:15:00Z`
  - logged_date: `2026-07-09`
  - estimated_calories: 640
  - estimated_protein_g: 38
  - estimated_carbs_g: 61
  - estimated_fat_g: 24
  - estimated_fiber_g: 10
  - serving_size_text: `1 bowl`
  - ai_summary: `Captured a burrito bowl with grilled chicken, rice, beans, corn, and avocado. Estimated calories are based on a standard lunch-sized portion.`
  - ai_confidence: 0.88
  - ai_model_source: `nv_ai`
  - identified_items:
    - name: `Grilled chicken`
      estimated_calories: 210
      estimated_protein_g: 32
      estimated_carbs_g: 0
      estimated_fat_g: 5
      portion_text: `120 g`
      confidence: 0.92
    - name: `Rice and beans`
      estimated_calories: 260
      estimated_protein_g: 8
      estimated_carbs_g: 46
      estimated_fat_g: 3
      portion_text: `1 cup`
      confidence: 0.85
    - name: `Avocado and toppings`
      estimated_calories: 170
      estimated_protein_g: 2
      estimated_carbs_g: 15
      estimated_fat_g: 16
      portion_text: `small scoop`
      confidence: 0.79
  - user_notes: `Felt filling, added extra salsa.`
  - is_favorite: true
  - analysis_status: `completed`
  - last_error_message: -
  - created_at: `2026-07-09T12:16:10Z`
  - updated_at: `2026-07-09T12:16:10Z`

- `meal_demo_2`
  - id: `meal_demo_2`
  - owner_uid: `user_demo_1`
  - profile_id: `user_demo_1`
  - meal_name: `Greek Yogurt Berry Parfait`
  - meal_type: `breakfast`
  - photo_url: `https://images.unsplash.com/photo-1488477181946-6428a0291777?w=800`
  - photo_storage_path: `meal_photos/user_demo_1/meal_demo_2.jpg`
  - captured_at: `2026-07-09T07:45:00Z`
  - logged_date: `2026-07-09`
  - estimated_calories: 320
  - estimated_protein_g: 24
  - estimated_carbs_g: 34
  - estimated_fat_g: 9
  - estimated_fiber_g: 6
  - serving_size_text: `1 glass`
  - ai_summary: `Captured yogurt layered with berries and granola. Estimated calories reflect a moderate breakfast portion.`
  - ai_confidence: 0.91
  - ai_model_source: `nv_ai`
  - identified_items:
    - name: `Greek yogurt`
      estimated_calories: 140
      estimated_protein_g: 18
      estimated_carbs_g: 8
      estimated_fat_g: 4
      portion_text: `170 g`
      confidence: 0.94
    - name: `Mixed berries`
      estimated_calories: 50
      estimated_protein_g: 1
      estimated_carbs_g: 12
      estimated_fat_g: 0
      portion_text: `1/2 cup`
      confidence: 0.9
    - name: `Granola`
      estimated_calories: 130
      estimated_protein_g: 5
      estimated_carbs_g: 14
      estimated_fat_g: 5
      portion_text: `1/3 cup`
      confidence: 0.86
  - user_notes: `No honey added.`
  - is_favorite: false
  - analysis_status: `completed`
  - last_error_message: -
  - created_at: `2026-07-09T07:46:02Z`
  - updated_at: `2026-07-09T07:46:02Z`

- `meal_demo_3`
  - id: `meal_demo_3`
  - owner_uid: `user_demo_2`
  - profile_id: `user_demo_2`
  - meal_name: `Salmon Salad Plate`
  - meal_type: `dinner`
  - photo_url: `https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=800`
  - photo_storage_path: `meal_photos/user_demo_2/meal_demo_3.jpg`
  - captured_at: `2026-07-08T19:05:00Z`
  - logged_date: `2026-07-08`
  - estimated_calories: 510
  - estimated_protein_g: 36
  - estimated_carbs_g: 18
  - estimated_fat_g: 30
  - estimated_fiber_g: 7
  - serving_size_text: `1 plate`
  - ai_summary: `Captured baked salmon over greens with olive oil dressing and vegetables. Estimated calories reflect a balanced dinner portion.`
  - ai_confidence: 0.87
  - ai_model_source: `nv_ai`
  - identified_items:
    - name: `Baked salmon`
      estimated_calories: 290
      estimated_protein_g: 32
      estimated_carbs_g: 0
      estimated_fat_g: 18
      portion_text: `140 g`
      confidence: 0.9
    - name: `Mixed greens and vegetables`
      estimated_calories: 90
      estimated_protein_g: 3
      estimated_carbs_g: 14
      estimated_fat_g: 2
      portion_text: `2 cups`
      confidence: 0.88
    - name: `Olive oil dressing`
      estimated_calories: 130
      estimated_protein_g: 0
      estimated_carbs_g: 4
      estimated_fat_g: 10
      portion_text: `2 tbsp`
      confidence: 0.74
  - user_notes: `Restaurant meal, dressing on the side.`
  - is_favorite: true
  - analysis_status: `edited`
  - last_error_message: -
  - created_at: `2026-07-08T19:06:15Z`
  - updated_at: `2026-07-08T19:08:12Z`

- `meal_demo_4`
  - id: `meal_demo_4`
  - owner_uid: `user_demo_3`
  - profile_id: `user_demo_3`
  - meal_name: `Avocado Toast and Eggs`
  - meal_type: `breakfast`
  - photo_url: `https://images.unsplash.com/photo-1525351484163-7529414344d8?w=800`
  - photo_storage_path: `meal_photos/user_demo_3/meal_demo_4.jpg`
  - captured_at: `2026-07-07T08:25:00Z`
  - logged_date: `2026-07-07`
  - estimated_calories: 430
  - estimated_protein_g: 19
  - estimated_carbs_g: 31
  - estimated_fat_g: 24
  - estimated_fiber_g: 8
  - serving_size_text: `2 toasts with eggs`
  - ai_summary: `Captured avocado toast served with eggs. Estimated calories are based on two slices of toast and a standard egg portion.`
  - ai_confidence: 0.84
  - ai_model_source: `nv_ai`
  - identified_items:
    - name: `Avocado toast`
      estimated_calories: 300
      estimated_protein_g: 8
      estimated_carbs_g: 28
      estimated_fat_g: 18
      portion_text: `2 slices`
      confidence: 0.86
    - name: `Eggs`
      estimated_calories: 130
      estimated_protein_g: 11
      estimated_carbs_g: 3
      estimated_fat_g: 6
      portion_text: `2 eggs`
      confidence: 0.82
  - user_notes: `First meal logged during onboarding.`
  - is_favorite: false
  - analysis_status: `completed`
  - last_error_message: -
  - created_at: `2026-07-07T08:26:20Z`
  - updated_at: `2026-07-07T08:26:20Z`

## Notes
- The app defaults to **nvdata** because CalorieCam needs authenticated, persistent, user-scoped cloud sync.
- Meal images should be uploaded with `NVStorageService` first, then the resulting `photo_url` and `photo_storage_path` are stored in `meal_logs`.
- AI output should be normalized into the `meal_logs` schema before persistence so UI and analytics never depend on raw gateway response shapes.
- `analysis_status` allows the Home tab to show capture progress and recover gracefully from failed or retried analyses.
- Daily totals for Home and History should be derived from `meal_logs` client-side in this phase rather than stored redundantly.