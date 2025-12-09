<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Entry extends Model
{
    protected $fillable = [
        'date', 'mood', 'energy', 'highlight', 'struggle', 'learning', 'improve'
    ];
}
