# FTP Deployment Guide for Panorama Upload Endpoint

## FTP Credentials
- **Host:** ftp.yanabieperfumes.com or 145.79.20.173
- **Port:** 21
- **Username:** u784611111.u784611111
- **Password:** 9Vn/KALA>DAq+S0$
- **Directory:** /home/u784611111/domains/yanabieperfumes.com/public_html

## Steps to Deploy

### 1. Connect via FTP
Use FileZilla, WinSCP, or any FTP client with the credentials above.

### 2. Upload Controller File
- **Source:** `panorama_upload_controller.php` (provided)
- **Destination:** `app/Http/Controllers/Api/PanoramaController.php`
- **Path on server:** `/home/u784611111/domains/yanabieperfumes.com/public_html/app/Http/Controllers/Api/PanoramaController.php`

### 3. Update Routes File
- **File to edit:** `routes/api.php`
- **Path on server:** `/home/u784611111/domains/yanabieperfumes.com/public_html/routes/api.php`
- **Add these lines at the top:**
  ```php
  use App\Http\Controllers\Api\PanoramaController;
  ```
- **Add this route inside your API routes:**
  ```php
  Route::post('/admin/panorama/upload', [PanoramaController::class, 'upload']);
  ```

### 4. Create Storage Directory (if needed)
Ensure the storage directory exists and is writable:
- **Directory:** `storage/app/public/panorama`
- **Command via SSH:** `mkdir -p storage/app/public/panorama`
- **Permissions:** `chmod -R 775 storage/app/public`

### 5. Create Storage Link (if needed)
If the storage link doesn't exist:
- **Command via SSH:** `php artisan storage:link`
- **This creates:** `public/storage` -> `storage/app/public`

### 6. Test the Endpoint
Test the upload endpoint using Postman or curl:
```bash
curl -X POST https://yanabieperfumes.com/api/v1/admin/panorama/upload \
  -F "image=@/path/to/test/image.jpg" \
  -H "Accept: application/json"
```

Expected response:
```json
{
  "success": true,
  "message": "Image uploaded successfully",
  "data": {
    "url": "https://yanabieperfumes.com/storage/panorama/panorama_1234567890_abc123.jpg",
    "image": "https://yanabieperfumes.com/storage/panorama/panorama_1234567890_abc123.jpg",
    "path": "panorama/panorama_1234567890_abc123.jpg"
  }
}
```

## Troubleshooting

### If upload fails with 404:
- Check if the route is properly added to `routes/api.php`
- Clear route cache: `php artisan route:clear`
- Check if the URL prefix is correct (should be `/api/v1/admin/panorama/upload`)

### If upload fails with permission error:
- Check storage directory permissions
- Ensure the web server has write access to `storage/app/public`

### If upload fails with validation error:
- Check file size (max 10MB)
- Check file type (jpeg, jpg, png, gif only)

## Alternative: SSH Commands
If you have SSH access, you can run these commands directly:

```bash
# SSH to server
ssh -p 65002 u784611111@145.79.20.173

# Navigate to project directory
cd /home/u784611111/domains/yanabieperfumes.com/public_html

# Create controller
nano app/Http/Controllers/Api/PanoramaController.php
# (paste the controller code and save)

# Update routes
nano routes/api.php
# (add the use statement and route)

# Create storage directory
mkdir -p storage/app/public/panorama
chmod -R 775 storage/app/public

# Create storage link if needed
php artisan storage:link

# Clear cache
php artisan route:clear
php artisan config:clear
```
