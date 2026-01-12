# Popular Destinations API Integration

## Overview
This document describes the integration of the `/travel/v2/travel-destinations/popular_destination/` API endpoint for fetching popular travel destinations in the OnJourney mobile app.

## Architecture

### 1. API Client (`lib/core/api/api_client.dart`)
- Centralized HTTP client for API calls
- Handles timeouts, error responses, and JSON parsing
- Supports both GET and POST requests
- Includes proper error handling with custom `ApiException`

### 2. Data Models (`lib/features/home/data/models/destination_model.dart`)
- `DestinationModel` extends the domain `Destination` entity
- Handles JSON serialization/deserialization
- Supports flexible field mapping (e.g., `image_url` vs `imageUrl`)
- Includes type-safe parsing for numeric values

### 3. Service Layer (`lib/features/home/data/services/destination_service.dart`)
- `DestinationService` handles API communication
- Supports different response structures (`data`, `results`, or direct array)
- Provides error handling with custom exceptions

### 4. Repository Pattern (`lib/features/home/data/repositories/destination_repository_impl.dart`)
- Implements the `DestinationRepository` interface
- Acts as a bridge between service and domain layers
- Handles error translation and data conversion

### 5. Controller Updates (`lib/features/home/presentation/controllers/home_controller.dart`)
- Added API integration to `HomeController`
- Includes loading states and error handling
- Provides fallback data when API fails
- Added `refreshData()` method for manual refresh

### 6. UI Enhancements (`lib/features/home/presentation/widgets/popular_destinations.dart`)
- Added loading indicator during API calls
- Implemented error widget with retry functionality
- Maintains existing UI design and user experience

## API Endpoint

**URL:** `/travel/v2/travel-destinations/popular_destination/`
**Method:** GET
**Response Format:** JSON

### Expected Response Structure
The service supports multiple response formats:

```json
// Option 1: Data wrapper
{
  "data": [
    {
      "id": "1",
      "name": "Destination Name",
      "location": "City, Country",
      "image_url": "https://example.com/image.jpg",
      "rating": 4.5,
      "review_count": 1000
    }
  ]
}

// Option 2: Results wrapper
{
  "results": [
    // ... same structure as above
  ]
}

// Option 3: Direct array
[
  // ... same structure as above
]
```

### Field Mapping
- `id` → `id`
- `name` → `name`
- `location` → `location`
- `image_url` or `imageUrl` → `imageUrl`
- `rating` → `rating` (converted to double)
- `review_count` or `reviewCount` → `reviewCount` (converted to int)

## Error Handling

### Network Errors
- Connection timeouts (30 seconds)
- Network connectivity issues
- Server errors (4xx, 5xx)

### Fallback Strategy
When API calls fail, the app displays fallback data:
- 3 hardcoded popular destinations from Bali
- Maintains app functionality even without network
- Shows error message with retry option

### User Experience
- Loading indicator during API calls
- Error widget with retry button
- Seamless fallback to cached data
- No app crashes due to API failures

## Configuration

### Base URL
Update the base URL in `lib/core/api/api_client.dart`:
```dart
static const String baseUrl = 'https://your-api-domain.com';
```

### Dependencies
Added to `pubspec.yaml`:
```yaml
dependencies:
  http: ^1.1.0
```

## Usage

### Automatic Loading
Popular destinations are automatically loaded when the home screen initializes.

### Manual Refresh
```dart
// In your controller
await controller.refreshData();
```

### Error Recovery
Users can retry failed API calls by tapping the "Retry" button in the error widget.

## Testing

### Unit Tests
- Test API client with mock responses
- Test data model serialization/deserialization
- Test service layer error handling
- Test controller state management

### Integration Tests
- Test complete API flow
- Test error scenarios
- Test fallback behavior
- Test UI state changes

## Future Enhancements

1. **Caching**: Implement local caching for offline support
2. **Pagination**: Add support for paginated results
3. **Filtering**: Add filtering and sorting options
4. **Real-time Updates**: Implement WebSocket for real-time data
5. **Analytics**: Add API call analytics and monitoring
