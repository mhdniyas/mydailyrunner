@extends('layouts.app')

@section('content')

<div class="h-[80vh] flex flex-col animate__animated animate__fadeIn">
    <!-- Header -->
    <div class="flex items-center justify-between mb-4">
        <a href="/" class="h-10 w-10 flex items-center justify-center rounded-full bg-white/5 hover:bg-white/10 transition-colors">
            <i class="fa-solid fa-arrow-left"></i>
        </a>
        <h1 class="text-xl font-bold bg-clip-text text-transparent bg-gradient-to-r from-purple-400 to-cyan-400">
            Neural Chat
        </h1>
        <div class="w-10"></div> <!-- Spacer -->
    </div>

    <!-- Chat Area -->
    <div id="chat-box" class="flex-1 glass-card p-4 overflow-y-auto space-y-4 mb-4 custom-scrollbar">
        <!-- AI Greeting -->
        <div class="flex items-start gap-3">
            <div class="h-8 w-8 rounded-full bg-gradient-to-tr from-purple-500 to-cyan-500 flex items-center justify-center text-xs font-bold text-white shrink-0">
                AI
            </div>
            <div class="bg-white/5 p-3 rounded-2xl rounded-tl-none text-sm text-gray-200 shadow-sm border border-white/5">
                Hello. I'm your personal PsycheCoach. How are you feeling today?
            </div>
        </div>
    </div>

    <!-- Input Area -->
    <form id="chat-form" class="relative">
        <input type="text" id="user-input" 
               class="w-full bg-black/40 border border-white/10 rounded-full pl-6 pr-14 py-4 text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-purple-500/50 backdrop-blur-md transition-all shadow-lg"
               placeholder="Type a message..." autocomplete="off">
        
        <button type="submit" class="absolute right-2 top-2 h-10 w-10 bg-gradient-to-r from-purple-500 to-cyan-500 rounded-full flex items-center justify-center text-white shadow-lg hover:scale-105 active:scale-95 transition-transform disabled:opacity-50 disabled:cursor-not-allowed">
            <i class="fa-solid fa-paper-plane text-sm"></i>
        </button>
    </form>
</div>

<script>
    const chatBox = document.getElementById('chat-box');
    const form = document.getElementById('chat-form');
    const input = document.getElementById('user-input');
    const csrfToken = document.querySelector('meta[name="csrf-token"]').content;

    function appendMessage(text, sender) {
        const div = document.createElement('div');
        div.className = `flex items-start gap-3 ${sender === 'user' ? 'flex-row-reverse' : ''} animate__animated animate__fadeInUp animate__faster`;
        
        const avatar = sender === 'ai' 
            ? `<div class="h-8 w-8 rounded-full bg-gradient-to-tr from-purple-500 to-cyan-500 flex items-center justify-center text-xs font-bold text-white shrink-0">AI</div>`
            : `<div class="h-8 w-8 rounded-full bg-white/10 flex items-center justify-center text-xs font-bold text-white shrink-0"><i class="fa-solid fa-user"></i></div>`;

        const bubbleClass = sender === 'ai'
            ? 'bg-white/5 border-white/5 rounded-tl-none'
            : 'bg-purple-600/30 border-purple-500/20 rounded-tr-none';

        div.innerHTML = `
            ${avatar}
            <div class="${bubbleClass} p-3 rounded-2xl text-sm text-gray-200 shadow-sm border max-w-[80%]">
                ${text.replace(/\n/g, '<br>')}
            </div>
        `;
        
        chatBox.appendChild(div);
        chatBox.scrollTop = chatBox.scrollHeight;
    }

    form.addEventListener('submit', async (e) => {
        e.preventDefault();
        const text = input.value.trim();
        if (!text) return;

        // User Message
        appendMessage(text, 'user');
        input.value = '';
        input.disabled = true;

        // Loading Indicator
        const loadingId = 'loading-' + Date.now();
        const loadingDiv = document.createElement('div');
        loadingDiv.id = loadingId;
        loadingDiv.className = "flex items-start gap-3 animate__animated animate__fadeIn";
        loadingDiv.innerHTML = `
             <div class="h-8 w-8 rounded-full bg-gradient-to-tr from-purple-500 to-cyan-500 flex items-center justify-center text-xs font-bold text-white shrink-0">AI</div>
             <div class="bg-white/5 p-3 rounded-2xl rounded-tl-none text-sm text-gray-400 shadow-sm border border-white/5 flex gap-1 items-center h-10">
                <span class="w-1.5 h-1.5 bg-gray-400 rounded-full animate-bounce"></span>
                <span class="w-1.5 h-1.5 bg-gray-400 rounded-full animate-bounce delay-100"></span>
                <span class="w-1.5 h-1.5 bg-gray-400 rounded-full animate-bounce delay-200"></span>
             </div>
        `;
        chatBox.appendChild(loadingDiv);
        chatBox.scrollTop = chatBox.scrollHeight;

        try {
            const res = await fetch('{{ route('chat.send') }}', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'X-CSRF-TOKEN': csrfToken
                },
                body: JSON.stringify({ message: text })
            });
            const data = await res.json();
            
            document.getElementById(loadingId).remove();
            appendMessage(data.reply, 'ai');
        } catch (err) {
            document.getElementById(loadingId).remove();
            appendMessage('Error contacting AI.', 'ai');
        } finally {
            input.disabled = false;
            input.focus();
        }
    });
</script>

<style>
    .custom-scrollbar::-webkit-scrollbar { width: 6px; }
    .custom-scrollbar::-webkit-scrollbar-track { background: transparent; }
    .custom-scrollbar::-webkit-scrollbar-thumb { background: rgba(255,255,255,0.1); border-radius: 10px; }
    .custom-scrollbar::-webkit-scrollbar-thumb:hover { background: rgba(255,255,255,0.2); }
</style>

@endsection
