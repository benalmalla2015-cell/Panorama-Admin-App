<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class PanoramaController extends Controller
{
    /**
     * Upload panorama image to server
     * 
     * @param Request $request
     * @return \Illuminate\Http\JsonResponse
     */
    public function upload(Request $request)
    {
        // Validate the request
        $validator = Validator::make($request->all(), [
            'image' => 'required|image|mimes:jpeg,jpg,png,gif|max:10240', // Max 10MB
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $validator->errors()
            ], 422);
        }

        try {
            if ($request->hasFile('image')) {
                $file = $request->file('image');
                
                // Generate unique filename
                $filename = 'panorama_' . time() . '_' . uniqid() . '.' . $file->getClientOriginalExtension();
                
                // Store file in public/uploads/panoramas directory (separate from source code)
                $destinationPath = public_path('uploads/panoramas');
                
                // Create directory if it doesn't exist
                if (!file_exists($destinationPath)) {
                    mkdir($destinationPath, 0755, true);
                }
                
                // Move file to destination
                $file->move($destinationPath, $filename);
                
                // Generate URL
                $url = url('uploads/panoramas/' . $filename);
                
                return response()->json([
                    'success' => true,
                    'message' => 'Image uploaded successfully',
                    'data' => [
                        'url' => $url,
                        'image' => $url,
                        'path' => 'uploads/panoramas/' . $filename
                    ]
                ], 200);
            }

            return response()->json([
                'success' => false,
                'message' => 'No image file provided'
            ], 400);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Upload failed: ' . $e->getMessage()
            ], 500);
        }
    }
}
