@extends('layouts.app')

@section('content')

<div class="min-h-[60vh] flex flex-col items-center justify-center text-center space-y-8">
    
    <div class="relative">
        <!-- Progress Ring Placeholder -->
        <div class="w-40 h-40 rounded-full border-4 border-white/5 flex items-center justify-center relative">
            <div class="absolute inset-0 rounded-full border-4 border-cyan-500/20 border-t-cyan-400 animate-spin duration-[3000ms]"></div>
            
            <div class="flex flex-col">
                <span class="text-4xl font-bold text-white">{{ $daysLeft }}</span>
                <span class="text-xs text-gray-400 uppercase tracking-widest">Days Left</span>
            </div>
        </div>
    </div>

    <div class="max-w-xs space-y-2">
        <h1 class="text-2xl font-bold text-white">Gathering Data...</h1>
        <p class="text-gray-400 text-sm">
            I need a bit more context about your daily patterns before I can generate meaningful psychological guidance.
        </p>
    </div>

    <a href="/" class="btn-primary w-auto inline-flex items-center gap-2">
        <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="w-5 h-5">
            <path stroke-linecap="round" stroke-linejoin="round" d="M12 4.5v15m7.5-7.5h-15" />
        </svg>
        Add Another Entry
    </a>

</div>

@endsection
