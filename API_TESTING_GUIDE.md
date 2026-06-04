# API Testing Guide for Product Search

## Test the Product Search Endpoint

### Using curl
```bash
curl -X GET "https://yanabieperfumes.com/api/v1/products/suggestion-product?name=perfume&guest_id=1" \
  -H "Accept: application/json" \
  -H "X-localization: ar"
```

### Using Postman
1. **Method:** GET
2. **URL:** `https://yanabieperfumes.com/api/v1/products/suggestion-product`
3. **Headers:**
   - `Accept: application/json`
   - `X-localization: ar`
4. **Query Parameters:**
   - `name`: perfume (or any search term)
   - `guest_id`: 1

### Expected Response Formats
The endpoint should return data in one of these formats:

#### Format 1: Direct List
```json
[
  {
    "id": 1,
    "name": "Product Name",
    "price": 100
  }
]
```

#### Format 2: Object with 'products' key
```json
{
  "products": [
    {
      "id": 1,
      "name": "Product Name",
      "price": 100
    }
  ]
}
```

#### Format 3: Object with 'data' key
```json
{
  "data": [
    {
      "id": 1,
      "name": "Product Name",
      "price": 100
    }
  ]
}
```

#### Format 4: Object with 'suggestions' key
```json
{
  "suggestions": [
    {
      "id": 1,
      "name": "Product Name",
      "price": 100
    }
  ]
}
```

## Debugging Steps

### 1. Check Flutter Console Logs
Run the Flutter app and check the console output when searching for products. Look for:
- `Searching products with query: ...`
- `Search response status: ...`
- `Search response data: ...`
- `Response is List/Map with ...`
- `Final result count: ...`

### 2. Common Issues and Solutions

#### Issue: No results returned
**Possible causes:**
- API endpoint returns empty array
- Response format not recognized by the code
- Network connectivity issues

**Solutions:**
- Test the endpoint directly using curl/Postman
- Check the actual response format
- Update the LaravelApi code to handle the specific response format

#### Issue: API returns 404
**Possible causes:**
- Wrong endpoint URL
- Missing API version prefix

**Solutions:**
- Verify the correct endpoint URL
- Check if the endpoint exists in the Laravel backend routes

#### Issue: API returns 401/403
**Possible causes:**
- Authentication required
- Missing API token

**Solutions:**
- Add authentication headers if required
- Check if guest_id parameter is correct

#### Issue: API returns 500
**Possible causes:**
- Server error
- Database connection issues

**Solutions:**
- Check Laravel logs on the server
- Verify database connectivity

### 3. Enhanced Debugging in Flutter App

The enhanced code now includes detailed logging. When you search for products, check the Flutter console for:

```
Searching products with query: perfume
Search response status: 200
Search response data: {...}
Response is Map with keys: (products, data, etc.)
Found products list with X items
Final result count: X
```

If you see:
- `Unexpected response type: ...` - The API returned an unexpected format
- `No recognized list field in response` - The response structure doesn't match expected formats
- `Search products error: ...` - There was a network or server error

## Next Steps Based on Test Results

### If API works but Flutter doesn't show results:
1. Check the console logs for the exact response format
2. Update the `LaravelApi.searchProducts()` method to handle the specific format
3. Test again

### If API doesn't work:
1. Check Laravel backend routes for the correct endpoint
2. Verify the endpoint exists and is accessible
3. Check Laravel logs for server-side errors
4. Ensure the database has products to search

### If API works but returns empty results:
1. Verify the database has products
2. Check the search logic in the Laravel backend
3. Try different search terms
4. Check if there are any filters limiting results
