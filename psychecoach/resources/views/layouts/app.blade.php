<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}" class="dark">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ config('app.name', 'PsycheCoach') }}</title>
    
    <!-- Fonts & Icons -->
    <link rel="preconnect" href="https://fonts.bunny.net">
    <link href="https://fonts.bunny.net/css?family=outfit:300,400,600,700" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/animate.css/4.1.1/animate.min.css" />

    <meta name="csrf-token" content="{{ csrf_token() }}">

    <style>
        body { font-family: 'Outfit', sans-serif; }
    </style>

    @vite(['resources/css/app.css', 'resources/js/app.js'])
</head>
<body class="bg-[#020617] text-gray-100 antialiased min-h-screen flex flex-col items-center justify-center p-4">
    
    <div class="fixed top-4 right-4 z-50 flex items-center gap-2 px-3 py-1.5 rounded-full bg-white/5 backdrop-blur-md text-xs font-mono border border-white/10" id="status-pill">
        <span class="w-2 h-2 rounded-full bg-gray-500 transition-colors duration-500" id="status-dot"></span>
        <span class="text-gray-400 transition-colors" id="status-text">Checking...</span>
    </div>

    <div class="w-full max-w-md relative z-10">
        <!-- Background Decor -->
        <div class="fixed top-0 left-0 w-full h-full pointer-events-none -z-10 overflow-hidden">
             <div class="absolute top-[-10%] left-[-10%] w-96 h-96 bg-purple-600/20 rounded-full blur-3xl animate-pulse"></div>
             <div class="absolute bottom-[-10%] right-[-10%] w-96 h-96 bg-cyan-600/10 rounded-full blur-3xl"></div>
        </div>

        @yield('content')
    </div>

<script>
    async function checkStatus() {
        const dot = document.getElementById('status-dot');
        const text = document.getElementById('status-text');
        
        try {
            const res = await fetch('/status');
            const data = await res.json();
            
            if (data.status === 'online') {
                dot.className = "w-2 h-2 rounded-full bg-green-500 shadow-[0_0_10px_rgba(34,197,94,0.5)]";
                text.innerText = data.model_found ? "AI Online" : "Model Missing";
                text.className = data.model_found ? "text-green-300" : "text-yellow-300";
            } else {
                throw new Error('Offline');
            }
        } catch (e) {
            dot.className = "w-2 h-2 rounded-full bg-red-500 shadow-[0_0_10px_rgba(239,68,68,0.5)]";
            text.innerText = "AI Offline";
            text.className = "text-red-300";
        }
    }
    
    // Check every 10 seconds
    setInterval(checkStatus, 10000);
    checkStatus();
</script>
</body>
</html>
