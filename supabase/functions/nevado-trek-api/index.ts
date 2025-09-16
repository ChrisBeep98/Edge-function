import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient, SupabaseClient } from 'https://esm.sh/@supabase/supabase-js@2';

// Headers para CORS
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

// Initialize Supabase client
const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? '';
const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
const supabase: SupabaseClient = createClient(supabaseUrl, supabaseServiceKey);

const superadminToken = Deno.env.get('SUPERADMIN_TOKEN');

serve(async (req) => {
  // Manejo de la petición pre-vuelo de CORS
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const { action, data } = await req.json();
    const authHeader = req.headers.get('Authorization');
    const token = authHeader?.split(' ')[1];

    const protectedActions = [
      'create_tour', 'update_tour', 'delete_tour', 'get_all_tours',
      'create_itinerary', 'update_itinerary', 'delete_itinerary',
      'get_bookings', 'update_booking', 'delete_booking', 'get_itineraries'
    ];

    if (protectedActions.includes(action)) {
      if (!token || token !== superadminToken) {
        return new Response(JSON.stringify({ error: 'Unauthorized' }), { 
          status: 401, 
          headers: { ...corsHeaders, 'Content-Type': 'application/json' } 
        });
      }
    }

    let response;

    switch (action) {
      case 'create_tour':
        response = await createTour(data);
        break;
      case 'update_tour':
        response = await updateTour(data);
        break;
      case 'delete_tour':
        response = await deleteTour(data);
        break;
      case 'get_all_tours':
        response = await getAllTours();
        break;
      case 'create_itinerary':
        response = await createItinerary(data);
        break;
      case 'update_itinerary':
        response = await updateItinerary(data);
        break;
      case 'delete_itinerary':
        response = await deleteItinerary(data);
        break;
      case 'get_bookings':
        response = await getBookings(data);
        break;
      case 'update_booking':
        response = await updateBooking(data);
        break;
      case 'delete_booking':
        response = await deleteBooking(data);
        break;
      case 'create_booking':
        response = await createBooking(data);
        break;
      case 'get_itineraries':
        response = await getItineraries(data);
        break;
      default:
        response = new Response(JSON.stringify({ error: 'Unsupported action' }), { 
          status: 400, 
          headers: { ...corsHeaders, 'Content-Type': 'application/json' } 
        });
    }

    return response;

  } catch (error) {
    console.error('Error processing request:', error);
    return new Response(JSON.stringify({ error: 'Internal Server Error' }), { 
      status: 500, 
      headers: { ...corsHeaders, 'Content-Type': 'application/json' } 
    });
  }
});

// Tour Functions
async function createTour(data: any) {
  console.log('Creating tour with data:', data);
  try {
    const { error } = await supabase.from('tours').insert({ ...data, created_by: 'superadmin' });
    if (error) {
      console.error('Error creating tour:', error);
      return new Response(JSON.stringify({ error: error.message }), { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
    }
    console.log('Tour created successfully');
    return new Response(JSON.stringify({ message: 'Tour created successfully' }), { status: 201, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
  } catch (e) {
    console.error('Caught exception in createTour:', e);
    return new Response(JSON.stringify({ error: 'Caught exception in createTour' }), { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
  }
}

async function updateTour(data: any) {
  const { error } = await supabase.from('tours').update(data).eq('id', data.id);
  if (error) return new Response(JSON.stringify({ error: error.message }), { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
  return new Response(JSON.stringify({ message: 'Tour updated successfully' }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
}

async function deleteTour(data: any) {
  const { error } = await supabase.from('tours').delete().eq('id', data.id);
  if (error) return new Response(JSON.stringify({ error: error.message }), { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
  return new Response(JSON.stringify({ message: 'Tour deleted successfully' }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
}

async function getAllTours() {
  const { data, error } = await supabase.from('tours').select('*');
  if (error) return new Response(JSON.stringify({ error: error.message }), { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
  return new Response(JSON.stringify(data), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
}

// Itinerary Functions
async function createItinerary(data: any) {
    const { error } = await supabase.from('itineraries').insert(data);
    if (error) return new Response(JSON.stringify({ error: error.message }), { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
    return new Response(JSON.stringify({ message: 'Itinerary created successfully' }), { status: 201, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
}

async function updateItinerary(data: any) {
    const { error } = await supabase.from('itineraries').update(data).eq('id', data.id);
    if (error) return new Response(JSON.stringify({ error: error.message }), { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
    return new Response(JSON.stringify({ message: 'Itinerary updated successfully' }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
}

async function deleteItinerary(data: any) {
    const { error } = await supabase.from('itineraries').delete().eq('id', data.id);
    if (error) return new Response(JSON.stringify({ error: error.message }), { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
    return new Response(JSON.stringify({ message: 'Itinerary deleted successfully' }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
}

async function getItineraries(data: any) {
    let query = supabase.from('itineraries').select('*');
    if (data?.tour_id) query = query.eq('tour_id', data.tour_id);
    if (data?.id) query = query.eq('id', data.id);
    const { data: itineraries, error } = await query;
    if (error) return new Response(JSON.stringify({ error: error.message }), { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
    return new Response(JSON.stringify(itineraries), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
}

// Booking Functions
async function getBookings(data: any) {
    let query = supabase.from('bookings').select('*');
    if (data?.tour_id) query = query.eq('tour_id', data.tour_id);
    if (data?.status) query = query.eq('status', data.status);
    const { data: bookings, error } = await query;
    if (error) return new Response(JSON.stringify({ error: error.message }), { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
    return new Response(JSON.stringify(bookings), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
}

async function updateBooking(data: any) {
    const { error } = await supabase.from('bookings').update(data).eq('id', data.id);
    if (error) return new Response(JSON.stringify({ error: error.message }), { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
    return new Response(JSON.stringify({ message: 'Booking updated successfully' }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
}

async function deleteBooking(data: any) {
    const { error } = await supabase.from('bookings').delete().eq('id', data.id);
    if (error) return new Response(JSON.stringify({ error: error.message }), { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
    return new Response(JSON.stringify({ message: 'Booking deleted successfully' }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
}

async function createBooking(data: any) {
    const { tour_id, number_of_people } = data;

    if (!tour_id || !number_of_people) {
        return new Response(JSON.stringify({ error: 'tour_id and number_of_people are required' }), { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
    }

    const { data: tour, error: tourError } = await supabase.from('tours').select('*').eq('id', tour_id).single();

    if (tourError || !tour) {
        return new Response(JSON.stringify({ error: 'Tour not found' }), { status: 404, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
    }

    let applied_price;
    if (number_of_people === 1) {
        applied_price = tour.price_one;
    } else if (number_of_people === 2) {
        applied_price = tour.price_couple;
    } else if (number_of_people >= 3 && number_of_people <= 5) {
        applied_price = tour.price_three_to_five;
    } else {
        applied_price = tour.price_six_plus;
    }

    const bookingData = { ...data, applied_price };
    const { error: bookingError } = await supabase.from('bookings').insert(bookingData);

    if (bookingError) {
        return new Response(JSON.stringify({ error: bookingError.message }), { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
    }

    return new Response(JSON.stringify({ message: 'Booking created successfully' }), { status: 201, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
}