@extends('layouts.app')

@section('content')

<div class="space-y-6 pb-20 animate__animated animate__fadeIn">
    <!-- Header -->
    <header class="flex justify-between items-center py-4">
        <div>
            <h1 class="text-3xl font-bold bg-clip-text text-transparent bg-gradient-to-r from-purple-400 to-cyan-400">
                PsycheCoach
            </h1>
            <p class="text-sm text-gray-400">Daily Mindset Tracker</p>
        </div>
        <div class="flex gap-3">
             <a href="{{ route('chat') }}" class="h-10 w-10 rounded-full bg-white/5 hover:bg-white/10 flex items-center justify-center text-cyan-400 transition-colors" title="Chat with AI">
                <i class="fa-solid fa-comments"></i>
            </a>
            <div class="h-10 w-10 rounded-full bg-gradient-to-tr from-purple-500 to-cyan-500 flex items-center justify-center font-bold text-white shadow-lg shadow-purple-500/30">
                <i class="fa-solid fa-brain"></i>
            </div>
        </div>
    </header>

    @if(session('success'))
        <div class="glass-card border-l-4 border-green-500 p-4 animate__animated animate__bounceIn">
            <p class="text-green-300"><i class="fa-solid fa-check-circle mr-2"></i> {{ session('success') }}</p>
        </div>
    @endif

    <!-- Input Form -->
    <section class="glass-card p-6 animate__animated animate__fadeInUp">
        <h2 class="text-lg font-semibold mb-4 flex items-center gap-2">
            <span class="text-purple-400"><i class="fa-solid fa-pen-nib"></i></span> New Entry
        </h2>
        
        <form method="POST" action="{{ route('entry.store') }}" class="space-y-4">
            @csrf
            
            <!-- Date -->
            <div>
                <label class="block text-xs uppercase tracking-wider text-gray-400 mb-1">Date</label>
                <input type="date" name="date" value="{{ date('Y-m-d') }}" class="input-futuristic" required>
            </div>

            <!-- Mood & Energy Grid -->
            <div class="grid grid-cols-2 gap-4">
                <div>
                    <label class="block text-xs uppercase tracking-wider text-gray-400 mb-1"><i class="fa-solid fa-face-smile mr-1"></i> Mood</label>
                    <input type="number" name="mood" min="1" max="10" placeholder="5" class="input-futuristic text-center text-lg font-bold" required>
                </div>
                <div>
                    <label class="block text-xs uppercase tracking-wider text-gray-400 mb-1"><i class="fa-solid fa-bolt mr-1"></i> Energy</label>
                    <input type="number" name="energy" min="1" max="10" placeholder="5" class="input-futuristic text-center text-lg font-bold" required>
                </div>
            </div>

            <!-- Text Areas -->
            <div class="space-y-3">
                <div class="relative">
                    <i class="fa-solid fa-star absolute top-3.5 left-4 text-gray-500"></i>
                    <input type="text" name="highlight" placeholder="What went well?" class="input-futuristic pl-10">
                </div>
                <div class="relative">
                    <i class="fa-solid fa-cloud-rain absolute top-3.5 left-4 text-gray-500"></i>
                    <input type="text" name="struggle" placeholder="What was hard?" class="input-futuristic pl-10">
                </div>
                <div class="relative">
                    <i class="fa-solid fa-lightbulb absolute top-3.5 left-4 text-gray-500"></i>
                    <input type="text" name="learning" placeholder="What did you learn?" class="input-futuristic pl-10">
                </div>
                <div class="relative">
                     <i class="fa-solid fa-rocket absolute top-3.5 left-4 text-gray-500"></i>
                     <input type="text" name="improve" placeholder="How to improve?" class="input-futuristic pl-10">
                </div>
            </div>

            <button class="btn-primary mt-2">
                <i class="fa-solid fa-floppy-disk mr-2"></i> Save Daily Log
            </button>
        </form>
    </section>

    <!-- History -->
    <section class="animate__animated animate__fadeInUp animate__delay-1s">
        <div class="flex justify-between items-end mb-4">
            <h2 class="text-xl font-bold text-gray-200">History</h2>
            <a href="{{ route('guidance') }}" class="text-sm text-cyan-400 hover:text-cyan-300 transition-colors"><i class="fa-solid fa-wand-magic-sparkles mr-1"></i> Generate Guidance</a>
        </div>

        @if($entries->isEmpty())
            <div class="text-center py-10 opacity-50">
                <p>No data recorded yet.</p>
            </div>
        @else
            <div class="space-y-3">
            @foreach ($entries as $e)
                <div class="glass-card p-4 flex justify-between items-center group hover:bg-white/10 transition-colors cursor-default">
                    <div>
                        <div class="text-xs text-gray-400 uppercase tracking-widest">{{ \Carbon\Carbon::parse($e->date)->format('M d') }}</div>
                        <div class="font-medium text-gray-200 truncate w-48">{{ $e->highlight ?: 'Logged entry' }}</div>
                    </div>
                    <div class="flex items-center gap-2">
                        <div class="flex flex-col items-end">
                            <span class="text-xs text-purple-300"><i class="fa-solid fa-face-smile"></i></span>
                            <span class="font-bold text-white">{{ $e->mood }}</span>
                        </div>
                        <div class="w-[1px] h-6 bg-white/10"></div>
                        <div class="flex flex-col items-end">
                            <span class="text-xs text-cyan-300"><i class="fa-solid fa-bolt"></i></span>
                            <span class="font-bold text-white">{{ $e->energy }}</span>
                        </div>
                    </div>
                </div>
            @endforeach
            </div>
        @endif
    </section>
</div>

@endsection
