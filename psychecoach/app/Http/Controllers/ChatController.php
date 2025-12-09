<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;

class ChatController extends Controller
{
    public function index() {
        return view('chat.index');
    }

    public function send(Request $request) {
        $message = $request->input('message');
        
        $response = Http::timeout(600)->post('http://localhost:11434/api/generate', [
            'model' => env('OLLAMA_MODEL', 'qwen:3-code'),
            'prompt' => "User: $message\nAI:",
            'stream' => false,
        ]);

        return response()->json([
            'reply' => $response->json()['response'] ?? 'AI is offline or busy.'
        ]);
    }

    public function status() {
        try {
            // Check if Ollama is running and model exists
            $response = Http::timeout(2)->get('http://localhost:11434/api/tags');
            
            if ($response->successful()) {
                $models = $response->json()['models'] ?? [];
                $targetModel = env('OLLAMA_MODEL', 'qwen:3-code');
                
                // Helper to check partial match if tags have :latest etc
                $hasModel = collect($models)->contains(function ($m) use ($targetModel) {
                    return str_contains($m['name'], $targetModel);
                });

                return response()->json([
                    'status' => 'online', 
                    'model' => $targetModel,
                    'model_found' => $hasModel
                ]);
            }
        } catch (\Exception $e) {
            // Ollama offline
        }

        return response()->json(['status' => 'offline']);
    }
}
