# Business Hours Quick Reference

## Day Numbers
- `1` = Monday
- `2` = Tuesday
- `3` = Wednesday
- `4` = Thursday
- `5` = Friday
- `6` = Saturday
- `7` = Sunday

## Time Format
- **Format**: 24-hour format `HH:MM`
- **Examples**: 
  - `"06:00"` = 6:00 AM
  - `"09:00"` = 9:00 AM
  - `"18:00"` = 6:00 PM
  - `"22:00"` = 10:00 PM

## Business Hours Array Structure
```json
[
  {
    "day": 1,           // Monday
    "start_time": "09:00",
    "end_time": "18:00"
  },
  {
    "day": 2,           // Tuesday
    "start_time": "09:00",
    "end_time": "18:00"
  }
  // ... add more days as needed
]
```

## Example: Regular Business Hours (Mon-Fri, 9-6)
```json
[
  {"day": 1, "start_time": "09:00", "end_time": "18:00"},
  {"day": 2, "start_time": "09:00", "end_time": "18:00"},
  {"day": 3, "start_time": "09:00", "end_time": "18:00"},
  {"day": 4, "start_time": "09:00", "end_time": "18:00"},
  {"day": 5, "start_time": "09:00", "end_time": "18:00"}
]
```

## Example: Weekend Included with Different Hours
```json
[
  {"day": 1, "start_time": "09:00", "end_time": "18:00"},
  {"day": 2, "start_time": "09:00", "end_time": "18:00"},
  {"day": 3, "start_time": "09:00", "end_time": "18:00"},
  {"day": 4, "start_time": "09:00", "end_time": "18:00"},
  {"day": 5, "start_time": "09:00", "end_time": "18:00"},
  {"day": 6, "start_time": "10:00", "end_time": "16:00"},
  {"day": 7, "start_time": "10:00", "end_time": "16:00"}
]
```

## Example: Extended Hours on Specific Days
```json
[
  {"day": 1, "start_time": "06:00", "end_time": "22:00"},  // Long Monday
  {"day": 2, "start_time": "09:00", "end_time": "18:00"},  // Normal Tuesday
  {"day": 3, "start_time": "09:00", "end_time": "18:00"},  // Normal Wednesday
  {"day": 4, "start_time": "09:00", "end_time": "18:00"},  // Normal Thursday
  {"day": 5, "start_time": "09:00", "end_time": "21:00"},  // Extended Friday
  {"day": 6, "start_time": "08:00", "end_time": "20:00"}   // Long Saturday
]
```

## Booking Duration Options
| Value | Label |
|-------|-------|
| `15`  | 15 minutes |
| `30`  | 30 minutes |
| `45`  | 45 minutes |
| `60`  | 1 hour |
| `90`  | 1.5 hours |
| `120` | 2 hours |

## Configuration Limits
| Setting | Min | Max | Default |
|---------|-----|-----|---------|
| Available Booking Months | 1 | 12 | 1 |
| Max Booking Per Day | 1 | 50 | 5 |
| Max Booking Per Time | 1 | 10 | 3 |

## API Endpoints

### Create Preferences (After Shop Creation)
```
POST /api/shop/{shopId}/create-preferences
```

### Update Preferences (Edit Existing)
```
PUT /api/shop/{shopId}/update-preferences
```

## Important Notes
- **Always include at least one day** in the business_hours array
- **Times must be in 24-hour format** (HH:MM)
- **Day numbers are 1-7** (Monday to Sunday)
- **Excluded days** means the shop is closed that day
- **period_of_each_booking** is an integer (minutes) for create, but string for update API
