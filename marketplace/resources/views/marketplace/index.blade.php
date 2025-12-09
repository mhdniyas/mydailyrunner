@extends('layouts.mobile')

@section('title', 'CricketMart - Cricket Equipment & Gear')

@section('content')
@include('partials.categories')
@include('partials.deals-banner')
@include('partials.product-grid')
@include('partials.todays-deals')
@endsection