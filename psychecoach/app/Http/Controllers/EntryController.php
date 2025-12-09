<?php

namespace App\Http\Controllers;

use App\Models\Entry;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;

class EntryController extends Controller
{
    public function index() {
        $entries = Entry::orderBy('date', 'desc')->get();
        return view('entries.index', compact('entries'));
    }

    public function store(Request $request) {
        $validated = $request->validate([
            'date' => 'required|date',
            'mood' => 'required|integer|min:1|max:10',
            'energy' => 'required|integer|min:1|max:10',
            'highlight' => 'nullable|string',
            'struggle' => 'nullable|string',
            'learning' => 'nullable|string',
            'improve' => 'nullable|string',
        ]);

        Entry::create($validated);
        return redirect()->back()->with('success', 'Entry saved!');
    }

    public function guidance() {
        $entries = Entry::orderBy('date', 'desc')->take(10)->get()->reverse();

        if ($entries->count() < 10) {
            return view('guidance.notready', [
                'daysLeft' => 10 - $entries->count()
            ]);
        }

        // Build prompt
        $prompt = "You are a personal psychological growth coach.\n";
        $prompt .= "You will evaluate the last 10 days:\n\n";

        foreach ($entries as $e) {
            $prompt .= "Date: {$e->date}\n";
            $prompt .= "Mood: $e->mood, Energy: $e->energy\n";
            $prompt .= "Good: $e->highlight\n";
            $prompt .= "Hard: $e->struggle\n";
            $prompt .= "Learning: $e->learning\n";
            $prompt .= "Improve: $e->improve\n\n";
        }

        $prompt .= "Give:\n";
        $prompt .= "1) Patterns summary\n";
        $prompt .= "2) 3–5 focus areas\n";
        $prompt .= "3) A daily routine (10–20 mins)\n";
        $prompt .= "4) A 7-day action plan\n";

        // Call Ollama
        $response = Http::timeout(120)
            ->post('http://localhost:11434/api/generate', [
                'model' => env('OLLAMA_MODEL', 'qwen:3-code'),
                'prompt' => $prompt,
                'stream' => false,
            ]);

        $guidance = $response->json()['response'] ?? 'Error generating guidance.';

        return view('guidance.show', compact('guidance'));
    }
}
