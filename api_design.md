# AI Comprehensive Nutrient Tracking System
## API Design (FastAPI)

## Base URL
```
/api/v1
```

## Authentication
All endpoints require JWT token in Authorization header:
```
Authorization: Bearer <jwt_token>
```

## Endpoints

### Users
- `POST /users` - Create new user
- `GET /users/{user_id}` - Get user profile
- `PUT /users/{user_id}` - Update user profile
- `GET /users/{user_id}/preferences` - Get user preferences
- `PUT /users/{user_id}/preferences` - Update user preferences

### Food Entries
- `POST /food-entries` - Log food intake (natural language)
- `GET /food-entries` - Get food entries with filtering
- `GET /food-entries/{entry_id}` - Get specific food entry
- `DELETE /food-entries/{entry_id}` - Delete food entry

### Nutrient Summaries
- `GET /nutrients/today` - Get today's nutrient totals
- `GET /nutrients/yesterday` - Get yesterday's nutrient totals
- `GET /nutrients/date/{date}` - Get nutrients for specific date
- `GET /nutrients/week/{week_start}` - Get weekly nutrient totals
- `GET /nutrients/month/{month}` - Get monthly nutrient totals

### Insights & Analytics
- `GET /insights/summary` - Get overall nutrient summary and insights
- `GET /insights/deficiencies` - Get nutrient deficiencies
- `GET /insights/excess` - Get nutrient excess warnings
- `GET /insights/trends` - Get nutrient trends over time
- `GET /insights/balance` - Get diet balance assessment
- `POST /insights/query` - Ask specific nutrition questions

### Meal Templates & Learning
- `POST /meal-templates` - Create meal template from frequent meals
- `GET /meal-templates` - Get user's meal templates
- `GET /meal-templates/suggest` - Get suggested meals based on history
- `POST /meal-templates/{template_id}/use` - Log a meal template

### Food Database
- `GET /foods/search` - Search food database
- `GET /foods/{food_id}` - Get specific food details
- `POST /foods` - Add custom food to database

## Request/Response Examples

### Log Food Intake
```
POST /food-entries
{
    "raw_input": "2 eggs and toast",
    "consumed_at": "2026-05-16T08:30:00Z"
}
```

Response:
```
{
    "id": "uuid",
    "raw_input": "2 eggs and toast",
    "parsed_items": [
        {
            "food_name": "egg",
            "quantity": 2,
            "unit": "count",
            "preparation": null
        },
        {
            "food_name": "bread",
            "quantity": 2,
            "unit": "slices",
            "preparation": null
        }
    ],
    "nutrients": {
        "calories": 320,
        "protein_g": 22,
        "carbohydrates_g": 38,
        "fat_g": 10,
        "fiber_g": 4,
        "sugars_g": 6
    },
    "confidence": 0.9
}
```

### Get Today's Nutrients
```
GET /nutrients/today
```

Response:
```
{
    "date": "2026-05-16",
    "totals": {
        "calories": 1850,
        "protein_g": 95,
        "carbohydrates_g": 220,
        "fat_g": 65,
        "fiber_g": 28,
        "sugars_g": 45
    },
    "micronutrients": {
        "vitamin_c_mg": 85,
        "vitamin_d_mcg": 5.2,
        "calcium_mg": 950,
        "iron_mg": 14,
        "potassium_mg": 3200
    },
    "percent_of_goals": {
        "calories": 0.74,
        "protein_g": 1.06,
        "carbohydrates_g": 0.73,
        "fat_g": 0.81,
        "fiber_g": 1.12
    },
    "insights": [
        "Your protein intake is excellent today!",
        "Consider adding more healthy fats to reach your goal."
    ]
}
```

## WebSocket Endpoints
- `ws:///ws/nutrients` - Real-time nutrient updates
- `ws:///ws/insights` - Real-time insights and suggestions

## Error Responses
Standard error format:
```
{
    "error": "error_code",
    "message": "Human readable message",
    "details": {}
}
```

## Rate Limiting
- 100 requests/minute per user
- Burst limit of 20 requests

## Data Models
See database_schema.sql for detailed data structures.
```